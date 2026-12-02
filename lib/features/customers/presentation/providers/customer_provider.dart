import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/firebase_service.dart';
import '../../data/models/customer_model.dart';
import '../../data/repositories/customer_repository.dart';

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepository();
});

final customersLoadingProvider = StateProvider<bool>((ref) {
  return FirebaseService.isConfigured;
});

final customersListProvider =
    StateNotifierProvider<CustomersNotifier, List<CustomerModel>>((ref) {
  final repo = ref.watch(customerRepositoryProvider);
  return CustomersNotifier(ref, repo);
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

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
