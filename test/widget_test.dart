import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sbbturfzone/app.dart';
import 'package:sbbturfzone/core/constants/app_strings.dart';
import 'package:sbbturfzone/core/constants/slot_config.dart';
import 'package:sbbturfzone/core/enums/booking_status.dart';
import 'package:sbbturfzone/core/enums/user_role.dart';
import 'package:sbbturfzone/core/services/backup_service.dart';
import 'package:sbbturfzone/core/utils/auth_error_helper.dart';
import 'package:sbbturfzone/features/auth/data/models/user_model.dart';
import 'package:sbbturfzone/features/auth/presentation/providers/auth_provider.dart';
import 'package:sbbturfzone/features/reports/presentation/screens/reports_screen.dart';
import 'package:sbbturfzone/features/settings/presentation/screens/settings_screen.dart';
import 'package:sbbturfzone/features/settings/presentation/screens/slot_price_settings_screen.dart';
import 'package:sbbturfzone/shared/widgets/app_error_dialog.dart';
import 'package:sbbturfzone/features/accounts/presentation/screens/accounts_screen.dart';
import 'package:sbbturfzone/features/booking/data/models/booking_model.dart';
import 'package:sbbturfzone/features/booking/presentation/widgets/slot_card.dart';
import 'package:sbbturfzone/features/booking/presentation/widgets/day_strip.dart';
import 'package:sbbturfzone/features/notifications/data/models/notification_model.dart';
import 'package:sbbturfzone/features/notifications/data/repositories/notifications_repository.dart';
import 'package:sbbturfzone/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:sbbturfzone/features/notifications/presentation/screens/notifications_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: SBBTurfZoneApp(),
      ),
    );
    expect(find.byType(SBBTurfZoneApp), findsOneWidget);
  });

  testWidgets('SlotCard renders without overflow on narrow width (320px)', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final slot = SlotConfig.defaultSlots.first;
    final booking = BookingModel(
      id: 'test_1',
      slotIndex: 0,
      customerName: 'মোঃ তানভীর আহমেদ',
      customerPhone: '01712345678',
      date: DateTime.now(),
      startTime: '06:00 AM',
      endTime: '07:30 AM',
      slotPrice: 2500,
      payable: 2500,
      advance: 1000,
      due: 1500,
      status: BookingStatus.advance,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              SlotCard(
                slot: slot,
                booking: null,
                onTap: () {},
              ),
              SlotCard(
                slot: slot,
                booking: booking,
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text(slot.timeRange), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('DayStrip renders with left/right arrows and updates date', (WidgetTester tester) async {
    DateTime selectedDate = DateTime(2026, 11, 23);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return DayStrip(
                selectedDate: selectedDate,
                onDateSelected: (newDate) {
                  setState(() {
                    selectedDate = newDate;
                  });
                },
              );
            },
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    expect(find.text('23'), findsOneWidget);

    // Tap right arrow
    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();
    expect(selectedDate.day, 24);

    // Tap left arrow
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expect(selectedDate.day, 23);
  });

  testWidgets('AccountsScreen renders without overflow on narrow width (320px)', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: AccountsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.dailyAccounts), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('NotificationsScreen only deletes seen or action-taken notifications',
      (WidgetTester tester) async {
    final repo = NotificationsRepository();
    repo.addNotification(
      NotificationItemModel(
        id: 'n1',
        title: 'বাকি টাকা',
        body: 'তানভীর · বাকি ৳১,৩০০',
        time: '09:00 AM',
        actionLabel: 'রিমাইন্ড করুন',
        category: 'payments',
        createdAt: DateTime(2026, 11, 29, 9, 0),
      ),
    );
    repo.addNotification(
      NotificationItemModel(
        id: 'n2',
        title: 'হোল্ড শেষ হচ্ছে',
        body: 'সাব্বির · 10:30 AM স্লট',
        time: '09:30 AM',
        actionLabel: 'কনফার্ম',
        category: 'calls',
        createdAt: DateTime(2026, 11, 29, 9, 30),
      ),
    );

    // Unseen and no action taken -> cannot delete
    expect(repo.deleteNotification('n1'), isFalse);
    expect(repo.getAllNotifications().length, 2);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationsRepositoryProvider.overrideWithValue(repo),
        ],
        child: const MaterialApp(
          home: NotificationsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('বাকি টাকা'), findsOneWidget);
    expect(find.text('হোল্ড শেষ হচ্ছে'), findsOneWidget);

    // Tapping delete on first (unseen/unactioned) item should NOT delete it
    await tester.tap(find.byIcon(Icons.delete_outline_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('হোল্ড শেষ হচ্ছে'), findsOneWidget);

    // Mark first item as seen -> now deleting it succeeds
    await tester.tap(find.text('দেখা হয়েছে').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('হোল্ড শেষ হচ্ছে'), findsNothing);
    expect(find.text('বাকি টাকা'), findsOneWidget);

    // Take action on remaining item -> now deleting it succeeds
    await tester.tap(find.text('রিমাইন্ড করুন'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('বাকি টাকা'), findsNothing);
    expect(find.text('কোনো নোটিফিকেশন নেই'), findsOneWidget);
  });

  testWidgets('AuthErrorHelper and AppErrorDialog handle Recaptcha/network errors cleanly',
      (WidgetTester tester) async {
    final streamErr = FirebaseAuthException(
      code: 'internal-error',
      message:
          'An internal error has occurred. [ unexpected end of stream on com.android.okhttp.Address@d7e2d0e6 ]',
    );
    final info = AuthErrorHelper.parse(streamErr);
    expect(info.title, 'ইন্টারনেট সংযোগ সমস্যা');
    expect(info.isRetryable, isTrue);

    final credErr = FirebaseAuthException(code: 'invalid-credential');
    final credInfo = AuthErrorHelper.parse(credErr);
    expect(credInfo.title, 'লগইন তথ্য সঠিক নয়');
    expect(credInfo.isRetryable, isFalse);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => AppErrorDialog.show(
                context,
                title: info.title,
                message: info.message,
                icon: info.icon,
                onRetry: () {},
              ),
              child: const Text('Show Error'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Show Error'));
    await tester.pumpAndSettle();
    expect(find.text('ইন্টারনেট সংযোগ সমস্যা'), findsOneWidget);
    expect(find.text('আবার চেষ্টা করুন'), findsOneWidget);
  });

  testWidgets('Authorization enforces role and report permissions',
      (WidgetTester tester) async {
    const restrictedSupervisor = UserModel(
      id: 'u2',
      name: 'সুপারভাইজার',
      phone: '01700000000',
      userId: 'sup1',
      role: UserRole.supervisor,
      turfName: 'Sabdi Bhai Bhai Turf Zone',
      canAddEditBooking: false,
      canViewReports: false,
      canGiveDiscount: false,
    );
    expect(restrictedSupervisor.isAdmin, isFalse);
    expect(restrictedSupervisor.isManagerOrAdmin, isFalse);
    expect(restrictedSupervisor.hasBookingPermission, isFalse);
    expect(restrictedSupervisor.hasReportsPermission, isFalse);
    expect(restrictedSupervisor.hasDiscountPermission, isFalse);

    const adminUser = UserModel(
      id: 'u1',
      name: 'অ্যাডমিন',
      phone: '01711000000',
      userId: 'admin',
      role: UserRole.admin,
      turfName: 'Sabdi Bhai Bhai Turf Zone',
      canAddEditBooking: false,
      canViewReports: false,
      canGiveDiscount: false,
    );
    expect(adminUser.isAdmin, isTrue);
    expect(adminUser.hasBookingPermission, isTrue);
    expect(adminUser.hasReportsPermission, isTrue);
    expect(adminUser.hasDiscountPermission, isTrue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWithValue(restrictedSupervisor),
        ],
        child: const MaterialApp(
          home: ReportsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('রিপোর্ট দেখার অনুমতি নেই'), findsOneWidget);
  });

  test('BackupService saves dated JSON file in separate SBBTurfZone_Backups folder',
      () async {
    final tempDir = await Directory.systemTemp.createTemp('sbb_backup_test_');
    addTearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    final now = DateTime(2026, 12, 2, 19, 10);
    final result = await BackupService.createLocalBackup(
      overrideBaseDir: tempDir,
      now: now,
    );

    expect(result.fileName, 'sbb_turf_backup_2026-12-02_19-10.json');
    expect(result.folderPath.endsWith(BackupService.folderName), isTrue);

    final file = File(result.filePath);
    expect(await file.exists(), isTrue);

    final decoded = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    expect(decoded['app'], 'Sabdi Bhai Bhai Turf Zone');
    expect(decoded['collections'], isA<Map<String, dynamic>>());
  });

  testWidgets('SettingsScreen shows Team, Slot Settings, and Backup for Admin',
      (WidgetTester tester) async {
    const adminUser = UserModel(
      id: 'u1',
      name: 'অ্যাডমিন',
      phone: '01711000000',
      userId: 'admin',
      role: UserRole.admin,
      turfName: 'Sabdi Bhai Bhai Turf Zone',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWithValue(adminUser),
        ],
        child: const MaterialApp(
          home: SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.teamAndAccounts), findsOneWidget);
    expect(find.text(AppStrings.slotPriceSettings), findsOneWidget);
    expect(find.text('ডেটা ব্যাকআপ ও শেয়ার'), findsOneWidget);
  });

  testWidgets('SlotPriceSettingsScreen allows editing slot time, count, and price',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SlotPriceSettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('মোট স্লট: 14টি'), findsOneWidget);
    expect(find.text('নতুন স্লট'), findsOneWidget);

    await tester.tap(find.text('06:00 AM – 07:30 AM'));
    await tester.pumpAndSettle();

    expect(find.text('স্লট ও সময় পরিবর্তন'), findsOneWidget);
    expect(find.text('স্লট মূল্য (৳)'), findsOneWidget);
  });
}
