import '../../../../core/services/firebase_service.dart';
import '../models/customer_model.dart';

class CustomerRepository {
  final List<CustomerModel> _customers = [];

  List<CustomerModel> getCustomers() => List.unmodifiable(_customers);

  CustomerModel? getById(String id) {
    try {
      return _customers.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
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
