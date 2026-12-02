import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/services/firebase_service.dart';
import '../../../../core/utils/date_utils.dart';
import '../models/booking_model.dart';

class BookingRepository {
  final List<BookingModel> _bookings = [];

  List<BookingModel> getAllBookings() => List.unmodifiable(_bookings);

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
    if (FirebaseService.isConfigured) {
      FirebaseService.firestore
          .collection(FirebaseService.bookingsCollection)
          .doc(booking.id)
          .set(booking.toMap())
          .catchError((_) {});
    }
  }

  void deleteBooking(String id) {
    _bookings.removeWhere((b) => b.id == id);
    if (FirebaseService.isConfigured) {
      FirebaseService.firestore
          .collection(FirebaseService.bookingsCollection)
          .doc(id)
          .delete()
          .catchError((_) {});
    }
  }

  Set<DateTime> getDatesWithBookings() {
    return _bookings.map((b) => DateTime(b.date.year, b.date.month, b.date.day)).toSet();
  }

  Future<void> syncFromFirestore() async {
    if (!FirebaseService.isConfigured) return;
    final snap = await FirebaseService.firestore
        .collection(FirebaseService.bookingsCollection)
        .get();
    _bookings
      ..clear()
      ..addAll(snap.docs.map((d) => BookingModel.fromMap(d.data(), d.id)));
  }

  Stream<List<BookingModel>> watchAllBookings() {
    if (!FirebaseService.isConfigured) {
      return Stream.value(List.unmodifiable(_bookings));
    }
    return FirebaseService.firestore
        .collection(FirebaseService.bookingsCollection)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snap) {
      _bookings
        ..clear()
        ..addAll(snap.docs.map((d) => BookingModel.fromMap(d.data(), d.id)));
      return List.unmodifiable(_bookings);
    });
  }
}
