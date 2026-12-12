import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/slot_config.dart';
import '../../../../core/enums/slot_period.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../customers/presentation/providers/customer_provider.dart';
import '../../../notifications/data/models/notification_model.dart';
import '../../../notifications/presentation/providers/notifications_provider.dart';
import '../../data/models/booking_model.dart';
import '../../data/repositories/booking_repository.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository();
});

final selectedDateProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

final bookingsLoadingProvider = StateProvider<bool>((ref) {
  return FirebaseService.isConfigured;
});

final bookingsProvider = StateNotifierProvider<BookingsNotifier, List<BookingModel>>((ref) {
  final repo = ref.watch(bookingRepositoryProvider);
  final selectedDate = ref.watch(selectedDateProvider);
  return BookingsNotifier(ref, repo, selectedDate);
});

class BookingsNotifier extends StateNotifier<List<BookingModel>> {
  final Ref _ref;
  final BookingRepository _repo;
  DateTime _currentDate;
  StreamSubscription<List<BookingModel>>? _sub;

  BookingsNotifier(this._ref, this._repo, this._currentDate)
      : super(_repo.getBookingsForDate(_currentDate)) {
    _sub = _repo.watchAllBookings().listen(
      (_) {
        if (mounted) {
          state = _repo.getBookingsForDate(_currentDate);
          Future.microtask(() {
            _ref.read(bookingsLoadingProvider.notifier).state = false;
          });
        }
      },
      onError: (_) {
        Future.microtask(() {
          _ref.read(bookingsLoadingProvider.notifier).state = false;
        });
      },
    );
  }

  void updateDate(DateTime date) {
    _currentDate = date;
    state = _repo.getBookingsForDate(date);
  }

  void saveBooking(BookingModel booking) {
    _repo.saveBooking(booking);
    state = _repo.getBookingsForDate(_currentDate);
    NotificationService.scheduleSlotReminder(booking);

    // Keep Firestore customers collection synced with bookings
    _ref
        .read(customerRepositoryProvider)
        .upsertFromBooking(booking, _repo.getAllBookings())
        .catchError((_) {});

    final bookedBy = booking.bookedByName.trim().isNotEmpty
        ? booking.bookedByName.trim()
        : 'স্টাফ';
    final now = DateTime.now();
    final title = 'নতুন বুকিং (${booking.startTime})';
    final body =
        '${booking.customerName} · ${booking.status.label} · বুক করেছেন: $bookedBy';

    NotificationService.showInstantNotification(title: title, body: body);

    _ref.read(notificationsProvider.notifier).addNotification(
          NotificationItemModel(
            id: 'booking_${booking.id}_${now.millisecondsSinceEpoch}',
            title: title,
            body: body,
            time: DateFormat('hh:mm a').format(now),
            actionLabel: booking.due > 0 ? 'রিমাইন্ড করুন' : 'দেখুন',
            category: booking.due > 0 ? 'payments' : 'other',
            createdAt: now,
            createdByUserId: booking.bookedByUserId,
            createdByName: bookedBy,
          ),
        );
  }

  void deleteBooking(String id, DateTime date) {
    _repo.deleteBooking(id);
    state = _repo.getBookingsForDate(_currentDate);
    NotificationService.cancelSlotReminder(id);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

final allBookingsProvider = Provider<List<BookingModel>>((ref) {
  ref.watch(bookingsProvider);
  return ref.watch(bookingRepositoryProvider).getAllBookings();
});

final slotsListProvider =
    StateNotifierProvider<SlotConfigNotifier, List<SlotDefinition>>((ref) {
  return SlotConfigNotifier();
});

class SlotConfigNotifier extends StateNotifier<List<SlotDefinition>> {
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _sub;

  SlotConfigNotifier() : super(SlotConfig.defaultSlots) {
    if (FirebaseService.isConfigured) {
      _sub = FirebaseService.firestore
          .collection(FirebaseService.configCollection)
          .doc('slots')
          .snapshots()
          .listen(
        (doc) {
          if (!mounted) return;
          final data = doc.data();
          if (data != null && data['slots'] is List) {
            final parsed = (data['slots'] as List)
                .whereType<Map>()
                .map((m) =>
                    SlotDefinition.fromMap(Map<String, dynamic>.from(m)))
                .toList()
              ..sort((a, b) => a.index.compareTo(b.index));
            if (parsed.isNotEmpty) {
              state = parsed;
            }
          }
        },
        onError: (_) {},
      );
    }
  }

  Future<void> _saveToFirestore(List<SlotDefinition> slots) async {
    if (!FirebaseService.isConfigured) return;
    await FirebaseService.firestore
        .collection(FirebaseService.configCollection)
        .doc('slots')
        .set({
      'slots': slots.map((s) => s.toMap()).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> updateSlot(
    int slotIndex, {
    required String startTime,
    required String endTime,
    required double defaultPrice,
    required SlotPeriod period,
  }) async {
    final updated = state
        .map(
          (s) => s.index == slotIndex
              ? s.copyWith(
                  startTime: startTime,
                  endTime: endTime,
                  defaultPrice: defaultPrice,
                  period: period,
                )
              : s,
        )
        .toList();
    state = updated;
    await _saveToFirestore(updated);
  }

  Future<void> addSlot({
    required String startTime,
    required String endTime,
    required double defaultPrice,
    required SlotPeriod period,
  }) async {
    final nextIndex = state.isEmpty
        ? 0
        : state.map((s) => s.index).reduce((a, b) => a > b ? a : b) + 1;
    final updated = [
      ...state,
      SlotDefinition(
        index: nextIndex,
        startTime: startTime,
        endTime: endTime,
        defaultPrice: defaultPrice,
        period: period,
      ),
    ];
    state = updated;
    await _saveToFirestore(updated);
  }

  Future<void> deleteSlot(int slotIndex) async {
    if (state.length <= 1) return;
    final updated = state.where((s) => s.index != slotIndex).toList();
    state = updated;
    await _saveToFirestore(updated);
  }

  Future<void> resetDefaults() async {
    state = SlotConfig.defaultSlots;
    await _saveToFirestore(SlotConfig.defaultSlots);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
