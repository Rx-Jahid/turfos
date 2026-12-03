import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../booking/presentation/providers/booking_provider.dart';
import '../../data/models/expense_model.dart';
import '../../data/models/quick_option_model.dart';
import '../../data/repositories/accounts_repository.dart';

final accountsRepositoryProvider = Provider<AccountsRepository>((ref) {
  return AccountsRepository();
});

final accountsLoadingProvider = StateProvider<bool>((ref) {
  return FirebaseService.isConfigured;
});

final accountsEntriesProvider = StateNotifierProvider<AccountsNotifier, List<ExpenseModel>>((ref) {
  final repo = ref.watch(accountsRepositoryProvider);
  final selectedDate = ref.watch(selectedDateProvider);
  return AccountsNotifier(ref, repo, selectedDate);
});

class AccountsNotifier extends StateNotifier<List<ExpenseModel>> {
  final Ref _ref;
  final AccountsRepository _repo;
  DateTime _currentDate;
  StreamSubscription<List<ExpenseModel>>? _sub;

  AccountsNotifier(this._ref, this._repo, this._currentDate)
      : super(_repo.getEntriesForDate(_currentDate)) {
    _sub = _repo.watchAllEntries().listen(
      (_) {
        if (mounted) {
          state = _repo.getEntriesForDate(_currentDate);
          Future.microtask(() {
            _ref.read(accountsLoadingProvider.notifier).state = false;
          });
        }
      },
      onError: (_) {
        Future.microtask(() {
          _ref.read(accountsLoadingProvider.notifier).state = false;
        });
      },
    );
  }

  void refresh(DateTime date) {
    _currentDate = date;
    state = _repo.getEntriesForDate(date);
  }

  Future<void> addEntry(ExpenseModel entry) async {
    state = _repo.getEntriesForDate(_currentDate);
    await _repo.addEntry(entry);
    if (mounted) {
      state = _repo.getEntriesForDate(_currentDate);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

final allAccountsEntriesProvider = Provider<List<ExpenseModel>>((ref) {
  ref.watch(accountsEntriesProvider);
  return ref.watch(accountsRepositoryProvider).getAllEntries();
});

final quickOptionsProvider = StateProvider<List<QuickOptionModel>>((ref) {
  return ref.watch(accountsRepositoryProvider).getQuickOptions(isIncome: false);
});
