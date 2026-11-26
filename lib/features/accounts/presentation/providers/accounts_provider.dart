import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../booking/presentation/providers/booking_provider.dart';
import '../../data/models/expense_model.dart';
import '../../data/models/quick_option_model.dart';
import '../../data/repositories/accounts_repository.dart';

final accountsRepositoryProvider = Provider<AccountsRepository>((ref) {
  return AccountsRepository();
});

final accountsEntriesProvider = StateNotifierProvider<AccountsNotifier, List<ExpenseModel>>((ref) {
  final repo = ref.watch(accountsRepositoryProvider);
  final selectedDate = ref.watch(selectedDateProvider);
  return AccountsNotifier(repo, selectedDate);
});

class AccountsNotifier extends StateNotifier<List<ExpenseModel>> {
  final AccountsRepository _repo;
  DateTime _currentDate;

  AccountsNotifier(this._repo, this._currentDate) : super(_repo.getEntriesForDate(_currentDate));

  void refresh(DateTime date) {
    _currentDate = date;
    state = _repo.getEntriesForDate(date);
  }

  void addEntry(ExpenseModel entry) {
    _repo.addEntry(entry);
    state = _repo.getEntriesForDate(_currentDate);
  }
}

final quickOptionsProvider = StateProvider<List<QuickOptionModel>>((ref) {
  return ref.watch(accountsRepositoryProvider).getQuickOptions(isIncome: false);
});
