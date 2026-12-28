import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/services/firebase_service.dart';
import '../../../../core/utils/date_utils.dart';
import '../models/expense_model.dart';
import '../models/quick_option_model.dart';

class AccountsRepository {
  final List<ExpenseModel> _entries = [];
  final List<QuickOptionModel> _quickOptions = [];

  static const String _quickOptionsDoc = 'quick_options';

  AccountsRepository() {
    _initQuickOptions();
    _syncQuickOptionsFromFirestore();
  }

  void _initQuickOptions() {
    _quickOptions.addAll([
      const QuickOptionModel(id: 'q1', name: 'বিদ্যুৎ বিল', defaultAmount: 500, isIncome: false),
      const QuickOptionModel(id: 'q2', name: 'পরিষ্কার', defaultAmount: 300, isIncome: false),
      const QuickOptionModel(id: 'q3', name: 'পানি', defaultAmount: 200, isIncome: false),
      const QuickOptionModel(id: 'q4', name: 'মেরামত', defaultAmount: 1000, isIncome: false),
      const QuickOptionModel(id: 'q5', name: 'বাল্ব / লাইট', defaultAmount: 150, isIncome: false),
      const QuickOptionModel(id: 'q6', name: 'ক্যান্টিন', defaultAmount: 300, isIncome: true),
      const QuickOptionModel(id: 'q7', name: 'জার্সি ভাড়া', defaultAmount: 200, isIncome: true),
      const QuickOptionModel(id: 'q8', name: 'বল ভাড়া', defaultAmount: 100, isIncome: true),
      const QuickOptionModel(id: 'q9', name: 'পার্কিং', defaultAmount: 50, isIncome: true),
      const QuickOptionModel(id: 'q10', name: 'বিজ্ঞাপন', defaultAmount: 1000, isIncome: true),
    ]);
  }

  void _syncQuickOptionsFromFirestore() {
    if (!FirebaseService.isConfigured) return;
    FirebaseService.firestore
        .collection(FirebaseService.configCollection)
        .doc(_quickOptionsDoc)
        .snapshots()
        .listen((DocumentSnapshot<Map<String, dynamic>> snap) {
      final data = snap.data();
      if (data == null) return;
      final list = data['items'] as List<dynamic>?;
      if (list == null) return;
      _quickOptions
        ..clear()
        ..addAll(list.map((raw) {
          final m = Map<String, dynamic>.from(raw as Map);
          return QuickOptionModel(
            id: m['id'] as String? ?? '',
            name: m['name'] as String? ?? '',
            defaultAmount: (m['defaultAmount'] as num?)?.toDouble() ?? 0,
            isIncome: m['isIncome'] as bool? ?? false,
          );
        }));
    }, onError: (_) {});
  }

  void _persistQuickOptions() {
    if (!FirebaseService.isConfigured) return;
    FirebaseService.firestore
        .collection(FirebaseService.configCollection)
        .doc(_quickOptionsDoc)
        .set({
      'items': _quickOptions
          .map((q) => {
                'id': q.id,
                'name': q.name,
                'defaultAmount': q.defaultAmount,
                'isIncome': q.isIncome,
              })
          .toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    }).catchError((_) {});
  }

  List<ExpenseModel> getAllEntries() => List.unmodifiable(_entries);

  List<ExpenseModel> getEntriesForDate(DateTime date) {
    final list =
        _entries.where((e) => AppDateUtils.isSameDay(e.date, date)).toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<QuickOptionModel> getQuickOptions({required bool isIncome}) {
    return _quickOptions.where((q) => q.isIncome == isIncome).toList();
  }

  Future<void> addEntry(ExpenseModel entry) async {
    _entries.add(entry);
    if (FirebaseService.isConfigured) {
      await FirebaseService.firestore
          .collection(FirebaseService.accountsCollection)
          .doc(entry.id)
          .set(entry.toMap());
    }
  }

  Stream<List<ExpenseModel>> watchAllEntries() {
    if (!FirebaseService.isConfigured) {
      return Stream.value(List.unmodifiable(_entries));
    }
    return FirebaseService.firestore
        .collection(FirebaseService.accountsCollection)
        .snapshots()
        .map((snap) {
      _entries
        ..clear()
        ..addAll(snap.docs.map((d) => ExpenseModel.fromMap(d.data(), d.id)));
      return List.unmodifiable(_entries);
    });
  }

  void addQuickOption(QuickOptionModel option) {
    _quickOptions.add(option);
    _persistQuickOptions();
  }

  void deleteQuickOption(String id) {
    _quickOptions.removeWhere((q) => q.id == id);
    _persistQuickOptions();
  }
}
