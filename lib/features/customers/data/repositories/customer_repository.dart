import '../../../../core/enums/booking_status.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../booking/data/models/booking_model.dart';
import '../models/customer_model.dart';

class CustomerRepository {
  final List<CustomerModel> _customers = [];

  static String normalizePhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('88') && digits.length > 11) {
      return digits.substring(2);
    }
    return digits;
  }

  List<CustomerModel> getCustomers() => List.unmodifiable(_customers);

  CustomerModel? getById(String id) {
    try {
      return _customers.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  CustomerModel? findByPhoneOrName(String phone, String name) {
    final normPhone = normalizePhone(phone);
    if (normPhone.isNotEmpty) {
      for (final c in _customers) {
        if (normalizePhone(c.phone) == normPhone) return c;
      }
    }
    final cleanName = name.trim().toLowerCase();
    if (cleanName.isNotEmpty) {
      for (final c in _customers) {
        if (c.name.trim().toLowerCase() == cleanName) return c;
      }
    }
    return null;
  }

  Future<void> saveCustomer(CustomerModel customer) async {
    final idx = _customers.indexWhere((c) => c.id == customer.id);
    if (idx >= 0) {
      _customers[idx] = customer;
    } else {
      _customers.add(customer);
    }
    if (FirebaseService.isConfigured) {
      await FirebaseService.firestore
          .collection(FirebaseService.customersCollection)
          .doc(customer.id)
          .set(customer.toMap());
    }
  }

  /// Creates or updates a customer record in Firestore whenever a booking is saved.
  Future<void> upsertFromBooking(
    BookingModel booking,
    List<BookingModel> allBookings,
  ) async {
    final name = booking.customerName.trim();
    final phone = booking.customerPhone.trim();
    if (name.isEmpty && phone.isEmpty) return;

    final existing = findByPhoneOrName(phone, name);
    final normPhone = normalizePhone(phone);
    final docId = existing?.id ??
        (normPhone.isNotEmpty
            ? 'cust_$normPhone'
            : 'cust_${DateTime.now().millisecondsSinceEpoch}');

    final matchingBookings = allBookings.where((b) {
      if (b.status == BookingStatus.free) return false;
      final bPhone = normalizePhone(b.customerPhone);
      if (normPhone.isNotEmpty && bPhone.isNotEmpty) {
        return bPhone == normPhone;
      }
      return b.customerName.trim().toLowerCase() == name.toLowerCase();
    }).toList();

    final totalBookings = matchingBookings.length;
    final totalPaid = matchingBookings.fold<double>(0, (s, b) => s + b.advance);
    final totalDiscount =
        matchingBookings.fold<double>(0, (s, b) => s + b.discountAmount);
    final discountBookingsCount =
        matchingBookings.where((b) => b.discountAmount > 0).length;
    final due = matchingBookings.fold<double>(0, (s, b) => s + b.due);

    final updated = CustomerModel(
      id: docId,
      name: name.isNotEmpty ? name : (existing?.name ?? 'গ্রাহক'),
      phone: phone.isNotEmpty ? phone : (existing?.phone ?? ''),
      totalBookings: totalBookings,
      totalPaid: totalPaid,
      totalDiscount: totalDiscount,
      discountBookingsCount: discountBookingsCount,
      due: due,
      rank: existing?.rank ?? 0,
      isRegular: (existing?.isRegular ?? false) || totalBookings >= 3,
    );

    await saveCustomer(updated);
  }

  Stream<List<CustomerModel>> watchCustomers() {
    if (!FirebaseService.isConfigured) {
      return Stream.value(List.unmodifiable(_customers));
    }
    return FirebaseService.firestore
        .collection(FirebaseService.customersCollection)
        .snapshots()
        .map((snap) {
      _customers
        ..clear()
        ..addAll(snap.docs.map((d) => CustomerModel.fromMap(d.data(), d.id)));
      return List.unmodifiable(_customers);
    });
  }
}
