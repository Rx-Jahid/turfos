import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/customer_model.dart';
import '../../data/repositories/customer_repository.dart';

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepository();
});

final customersListProvider = Provider<List<CustomerModel>>((ref) {
  return ref.watch(customerRepositoryProvider).getCustomers();
});
