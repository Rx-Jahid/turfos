import '../../../../core/enums/booking_status.dart';
import '../../../../core/utils/date_utils.dart';
import '../models/booking_model.dart';

class BookingRepository {
  final List<BookingModel> _bookings = [];

  BookingRepository() {
    _initSeedData();
  }

  void _initSeedData() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    _bookings.addAll([
      // 06:00 – 07:30 AM: রাকিব · 2,500 জমা · Paid
      BookingModel(
        id: 'b1',
        slotIndex: 0,
        date: today,
        startTime: '06:00 AM',
        endTime: '07:30 AM',
        slotPrice: 2500,
        status: BookingStatus.paid,
        customerName: 'রাকিব হোসেন',
        customerPhone: '01711-XXXXXX',
        customerAddress: 'ঢাকা',
        payable: 2500,
        advance: 2500,
        due: 0,
      ),
      // 07:30 – 09:00 AM: সাব্বির · অগ্রিম 1,000 · বাকি 1,500 · Advance
      BookingModel(
        id: 'b2',
        slotIndex: 1,
        date: today,
        startTime: '07:30 AM',
        endTime: '09:00 AM',
        slotPrice: 2500,
        status: BookingStatus.advance,
        customerName: 'সাব্বির আহমেদ',
        customerPhone: '01822-XXXXXX',
        customerAddress: 'নারায়ণগঞ্জ',
        payable: 2500,
        advance: 1000,
        due: 1500,
      ),
      // 10:30 – 12:00 PM: তানভীর · হোল্ড · Hold
      BookingModel(
        id: 'b3',
        slotIndex: 3,
        date: today,
        startTime: '10:30 AM',
        endTime: '12:00 PM',
        slotPrice: 2200,
        status: BookingStatus.hold,
        customerName: 'তানভীর রহমান',
        customerPhone: '01644-XXXXXX',
        payable: 2200,
        advance: 0,
        due: 2200,
      ),
      // 01:30 – 03:00 PM: ইমরান · ফ্রি স্লট · রিওয়ার্ড · Winner
      BookingModel(
        id: 'b4',
        slotIndex: 5,
        date: today,
        startTime: '01:30 PM',
        endTime: '03:00 PM',
        slotPrice: 2200,
        status: BookingStatus.winner,
        customerName: 'ইমরান খান',
        customerPhone: '01933-XXXXXX',
        payable: 0,
        advance: 0,
        due: 0,
        note: 'ফ্রি স্লট · রিওয়ার্ড',
      ),
      // 06:00 – 07:30 PM: শাকিল · অগ্রিম 1,500 · বাকি 1,500 · Advance
      BookingModel(
        id: 'b5',
        slotIndex: 8,
        date: today,
        startTime: '06:00 PM',
        endTime: '07:30 PM',
        slotPrice: 3000,
        status: BookingStatus.advance,
        customerName: 'শাকিল মিয়া',
        customerPhone: '01555-XXXXXX',
        payable: 3000,
        advance: 1500,
        due: 1500,
      ),
    ]);
  }

  List<BookingModel> getBookingsForDate(DateTime date) {
    return _bookings.where((b) => AppDateUtils.isSameDay(b.date, date)).toList();
  }

  BookingModel? getBookingForSlot(DateTime date, int slotIndex) {
    try {
      return _bookings.firstWhere(
        (b) => AppDateUtils.isSameDay(b.date, date) && b.slotIndex == slotIndex,
      );
    } catch (_) {
      return null;
    }
  }

  void saveBooking(BookingModel booking) {
    final idx = _bookings.indexWhere((b) => b.id == booking.id);
    if (idx >= 0) {
      _bookings[idx] = booking;
    } else {
      _bookings.add(booking);
    }
  }

  void deleteBooking(String id) {
    _bookings.removeWhere((b) => b.id == id);
  }

  Set<DateTime> getDatesWithBookings() {
    return _bookings.map((b) => DateTime(b.date.year, b.date.month, b.date.day)).toSet();
  }
}
