import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/slot_config.dart';
import '../../data/models/booking_model.dart';
import '../../data/repositories/booking_repository.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository();
});

final selectedDateProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

final bookingsProvider = StateNotifierProvider<BookingsNotifier, List<BookingModel>>((ref) {
  final repo = ref.watch(bookingRepositoryProvider);
  return BookingsNotifier(repo);
});

class BookingsNotifier extends StateNotifier<List<BookingModel>> {
  final BookingRepository _repo;

  BookingsNotifier(this._repo) : super(_repo.getBookingsForDate(DateTime.now()));

  void updateDate(DateTime date) {
    state = _repo.getBookingsForDate(date);
  }

  void saveBooking(BookingModel booking) {
    _repo.saveBooking(booking);
    state = _repo.getBookingsForDate(booking.date);
  }

  void deleteBooking(String id, DateTime date) {
    _repo.deleteBooking(id);
    state = _repo.getBookingsForDate(date);
  }
}

final slotsListProvider = Provider<List<SlotDefinition>>((ref) {
  return SlotConfig.defaultSlots;
});
