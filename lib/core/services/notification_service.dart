import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../constants/app_colors.dart';
import '../../features/booking/data/models/booking_model.dart';
import 'firebase_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await FirebaseService.init();
}

/// Handles both Firebase Cloud Messaging (remote push notifications) and
/// scheduled local slot reminders for turf staff/managers.
class NotificationService {
  NotificationService._();

  static final FlutterLocalNotificationsPlugin _localPlugin =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'sbb_turf_reminders',
    'Turf Slot Reminders',
    description: 'টার্ফ স্লট বুকিং ও রিমাইন্ডার নোটিফিকেশন',
    importance: Importance.high,
  );

  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    try {
      tz.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Dhaka'));

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings();
      const initSettings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
        macOS: darwinInit,
      );

      await _localPlugin.initialize(initSettings);

      final androidPlugin =
          _localPlugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(_channel);
      await androidPlugin?.requestNotificationsPermission();

      if (FirebaseService.isConfigured) {
        await _initFcm();
      }
      _initialized = true;
    } catch (e) {
      debugPrint('NotificationService init skipped: $e');
    }
  }

  static Future<void> _initFcm() async {
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      // Show foreground FCM notifications using flutter_local_notifications
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final notification = message.notification;
        if (notification != null) {
          final title = notification.title ?? 'Sabdi Bhai Bhai Turf Zone';
          final body = notification.body ?? '';
          showInstantNotification(title: title, body: body);
          _saveIncomingNotification(title: title, body: body);
        }
      });

      final token = await messaging.getToken();
      if (token != null) {
        await _saveFcmToken(token);
      }
      messaging.onTokenRefresh.listen(_saveFcmToken);
    } catch (e) {
      debugPrint('FCM setup skipped: $e');
    }
  }

  static Future<void> _saveFcmToken(String token) async {
    if (!FirebaseService.isConfigured) return;
    final uid = FirebaseService.auth.currentUser?.uid;
    if (uid == null) return;
    try {
      await FirebaseService.firestore.collection('fcm_tokens').doc(uid).set({
        'token': token,
        'tokens': FieldValue.arrayUnion([token]),
        'platform': defaultTargetPlatform.name,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Failed to save FCM token: $e');
    }
  }

  /// Registers the current device's FCM token under the signed-in user.
  static Future<void> registerCurrentUserToken() async {
    if (!FirebaseService.isConfigured) return;
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await _saveFcmToken(token);
      }
    } catch (_) {}
  }

  /// Removes this device's FCM token from the current user on logout so
  /// a subsequent user on the same device won't receive the previous user's pushes.
  static Future<void> unregisterCurrentUserToken() async {
    if (!FirebaseService.isConfigured) return;
    final uid = FirebaseService.auth.currentUser?.uid;
    if (uid == null) return;
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await FirebaseService.firestore
            .collection('fcm_tokens')
            .doc(uid)
            .update({
          'tokens': FieldValue.arrayRemove([token]),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (_) {}
  }

  static Future<void> _saveIncomingNotification({
    required String title,
    required String body,
    String category = 'other',
    String actionLabel = 'দেখুন',
  }) async {
    if (!FirebaseService.isConfigured) return;
    try {
      final now = DateTime.now();
      await FirebaseService.firestore
          .collection(FirebaseService.notificationsCollection)
          .add({
        'title': title,
        'body': body,
        'time': DateFormat('hh:mm a').format(now),
        'actionLabel': actionLabel,
        'category': category,
        'isSeen': false,
        'isActionTaken': false,
        'createdAt': Timestamp.fromDate(now),
      });
    } catch (e) {
      debugPrint('Failed to save notification: $e');
    }
  }

  static Future<void> showInstantNotification({
    required String title,
    required String body,
    int? id,
  }) async {
    if (!_initialized) return;
    try {
      await _localPlugin.show(
        id ?? DateTime.now().millisecondsSinceEpoch.remainder(100000),
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
            color: AppColors.primaryDark,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
      );
    } catch (e) {
      debugPrint('Failed to show notification: $e');
    }
  }

  /// Schedules a reminder notification [minutesBefore] minutes before the booked slot starts.
  static Future<void> scheduleSlotReminder(
    BookingModel booking, {
    int minutesBefore = 30,
  }) async {
    if (!_initialized) return;
    try {
      final slotStart = _parseSlotStart(booking.date, booking.startTime);
      if (slotStart == null) return;

      final reminderTime = slotStart.subtract(Duration(minutes: minutesBefore));
      if (reminderTime.isBefore(DateTime.now())) return;

      final scheduledTz = tz.TZDateTime.from(reminderTime, tz.local);
      final notifId = booking.id.hashCode & 0x7FFFFFFF;

      await _localPlugin.zonedSchedule(
        notifId,
        'স্লট রিমাইন্ডার (${booking.startTime})',
        '${booking.customerName} · ${booking.customerPhone} — $minutesBefore মিনিট পর খেলা শুরু হবে।',
        scheduledTz,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
            color: AppColors.primaryDark,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      debugPrint('Failed to schedule slot reminder: $e');
    }
  }

  static Future<void> cancelSlotReminder(String bookingId) async {
    if (!_initialized) return;
    try {
      await _localPlugin.cancel(bookingId.hashCode & 0x7FFFFFFF);
    } catch (e) {
      debugPrint('Failed to cancel slot reminder: $e');
    }
  }

  static DateTime? _parseSlotStart(DateTime date, String startTime) {
    try {
      final parsedTime = DateFormat('hh:mm a').parse(startTime.trim());
      return DateTime(
        date.year,
        date.month,
        date.day,
        parsedTime.hour,
        parsedTime.minute,
      );
    } catch (_) {
      return null;
    }
  }
}
