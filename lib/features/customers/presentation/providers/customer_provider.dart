import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/enums/booking_status.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../booking/data/models/booking_model.dart';
import '../../../booking/presentation/providers/booking_provider.dart';
import '../../data/models/customer_model.dart';
import '../../data/repositories/customer_repository.dart';

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepository();
});

final customersLoadingProvider = StateProvider<bool>((ref) {
  return FirebaseService.isConfigured;
});

final _firestoreCustomersProvider =
    StateNotifierProvider<CustomersNotifier, List<CustomerModel>>((ref) {
  final repo = ref.watch(customerRepositoryProvider);
  return CustomersNotifier(ref, repo);
});

/// Combines registered Firestore customers with historical customers derived
/// from bookings so both newly added customers and old booking customers
/// are always visible with accurate totals and ranks.
final customersListProvider = Provider<List<CustomerModel>>((ref) {
  final storedCustomers = ref.watch(_firestoreCustomersProvider);
  final allBookings = ref.watch(allBookingsProvider);

  final Map<String, CustomerModel> merged = {};

  String keyFor(String phone, String name) {
    final norm = CustomerRepository.normalizePhone(phone);
    if (norm.isNotEmpty) return 'p:$norm';
    return 'n:${name.trim().toLowerCase()}';
  }

  for (final c in storedCustomers) {
    final k = keyFor(c.phone, c.name);
    merged[k] = c;
  }

  // Aggregate live stats from non-free bookings
  final Map<String, List<BookingModel>> bookingsByKey = {};
  for (final b in allBookings) {
    if (b.status == BookingStatus.free) continue;
    final name = b.customerName.trim();
    final phone = b.customerPhone.trim();
    if (name.isEmpty && phone.isEmpty) continue;
    final k = keyFor(phone, name);
    bookingsByKey.putIfAbsent(k, () => []).add(b);
  }

  for (final entry in bookingsByKey.entries) {
    final k = entry.key;
    final list = entry.value;
    final first = list.first;
    final existing = merged[k];

    final totalBookings = list.length;
    final totalPaid = list.fold<double>(0, (s, b) => s + b.advance);
    final totalDiscount =
        list.fold<double>(0, (s, b) => s + b.discountAmount);
    final discountBookingsCount =
        list.where((b) => b.discountAmount > 0).length;
    final due = list.fold<double>(0, (s, b) => s + b.due);

    final normPhone =
        CustomerRepository.normalizePhone(first.customerPhone);
    final id = existing?.id ??
        (normPhone.isNotEmpty
            ? 'cust_$normPhone'
            : 'cust_${first.customerName.trim().hashCode.abs()}');

    merged[k] = CustomerModel(
      id: id,
      name: existing?.name.isNotEmpty == true
          ? existing!.name
          : first.customerName.trim(),
      phone: existing?.phone.isNotEmpty == true
          ? existing!.phone
          : first.customerPhone.trim(),
      totalBookings: totalBookings,
      totalPaid: totalPaid,
      totalDiscount: totalDiscount,
      discountBookingsCount: discountBookingsCount,
      due: due,
      rank: 0,
      isRegular: (existing?.isRegular ?? false) || totalBookings >= 3,
    );
  }

  final sorted = merged.values.toList()
    ..sort((a, b) {
      final cmp = b.totalBookings.compareTo(a.totalBookings);
      if (cmp != 0) return cmp;
      return b.totalPaid.compareTo(a.totalPaid);
    });

  return [
    for (int i = 0; i < sorted.length; i++)
      CustomerModel(
        id: sorted[i].id,
        name: sorted[i].name,
        phone: sorted[i].phone,
        totalBookings: sorted[i].totalBookings,
        totalPaid: sorted[i].totalPaid,
        totalDiscount: sorted[i].totalDiscount,
        discountBookingsCount: sorted[i].discountBookingsCount,
        due: sorted[i].due,
        rank: i + 1,
        isRegular: sorted[i].isRegular,
      ),
  ];
});

class CustomersNotifier extends StateNotifier<List<CustomerModel>> {
  final Ref _ref;
  final CustomerRepository _repo;
  StreamSubscription<List<CustomerModel>>? _sub;

  CustomersNotifier(this._ref, this._repo) : super(_repo.getCustomers()) {
    _sub = _repo.watchCustomers().listen(
      (customers) {
        if (mounted) {
          state = customers;
          Future.microtask(() {
            _ref.read(customersLoadingProvider.notifier).state = false;
          });
        }
      },
      onError: (_) {
        Future.microtask(() {
          _ref.read(customersLoadingProvider.notifier).state = false;
        });
      },
    );
  }

  Future<void> saveCustomer(CustomerModel customer) async {
    await _repo.saveCustomer(customer);
    if (!FirebaseService.isConfigured && mounted) {
      state = _repo.getCustomers();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
