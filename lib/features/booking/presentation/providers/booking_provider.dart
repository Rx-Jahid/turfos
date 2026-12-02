import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/slot_config.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/services/notification_service.dart';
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

final slotsListProvider = Provider<List<SlotDefinition>>((ref) {
  return SlotConfig.defaultSlots;
});
