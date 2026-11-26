import '../../../../core/utils/date_utils.dart';
import '../models/expense_model.dart';
import '../models/quick_option_model.dart';

class AccountsRepository {
  final List<ExpenseModel> _entries = [];
  final List<QuickOptionModel> _quickOptions = [];

  AccountsRepository() {
    _initSeedData();
  }

  void _initSeedData() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final twoDaysAgo = today.subtract(const Duration(days: 2));
    final threeDaysAgo = today.subtract(const Duration(days: 3));

    _entries.addAll([
      // --- Today's Entries ---
      ExpenseModel(
        id: 'e1',
        description: '06:00 AM · রাকিব',
        amount: 2500,
        date: today,
        isIncome: true,
        customerName: 'রাকিব',
        statusLabel: 'পরিশোধ',
      ),
      ExpenseModel(
        id: 'e2',
        description: '07:30 AM · সাব্বির',
        amount: 1000,
        date: today,
        isIncome: true,
        customerName: 'সাব্বির',
        statusLabel: 'অগ্রিম',
      ),
      ExpenseModel(
        id: 'e3',
        description: '06:00 PM · শাকিল',
        amount: 1500,
        date: today,
        isIncome: true,
        customerName: 'শাকিল',
        statusLabel: 'অগ্রিম',
      ),
      ExpenseModel(
        id: 'e4',
        description: 'ক্যান্টিন বিক্রি',
        amount: 300,
        date: today,
        isIncome: true,
        statusLabel: 'অন্যান্য আয়',
      ),
      ExpenseModel(
        id: 'e5',
        description: 'বিদ্যুৎ বিল',
        amount: 500,
        date: today,
        isIncome: false,
      ),
      ExpenseModel(
        id: 'e6',
        description: 'পরিষ্কার-পরিচ্ছন্নতা',
        amount: 300,
        date: today,
        isIncome: false,
      ),

      // --- Yesterday's Entries (গতকাল) ---
      ExpenseModel(
        id: 'y1',
        description: '06:00 AM · ইমন চৌধুরী',
        amount: 2500,
        date: yesterday,
        isIncome: true,
        customerName: 'ইমন চৌধুরী',
        statusLabel: 'পরিশোধ',
      ),
      ExpenseModel(
        id: 'y2',
        description: '07:30 PM · জামিল হোসেন',
        amount: 3000,
        date: yesterday,
        isIncome: true,
        customerName: 'জামিল হোসেন',
        statusLabel: 'পরিশোধ',
      ),
      ExpenseModel(
        id: 'y3',
        description: '09:00 PM · তানভীর আহমেদ',
        amount: 1500,
        date: yesterday,
        isIncome: true,
        customerName: 'তানভীর আহমেদ',
        statusLabel: 'অগ্রিম',
      ),
      ExpenseModel(
        id: 'y4',
        description: 'ক্যান্টিন স্ন্যাক্স বিক্রি',
        amount: 450,
        date: yesterday,
        isIncome: true,
        statusLabel: 'অন্যান্য আয়',
      ),
      ExpenseModel(
        id: 'y5',
        description: 'ফুটবল ও নেট ক্রয়',
        amount: 850,
        date: yesterday,
        isIncome: false,
      ),
      ExpenseModel(
        id: 'y6',
        description: 'পানি সরবরাহ বিল',
        amount: 200,
        date: yesterday,
        isIncome: false,
      ),

      // --- 2 Days Ago Entries (পরশু) ---
      ExpenseModel(
        id: 't1',
        description: '09:00 AM · তারেক আজিজ',
        amount: 2300,
        date: twoDaysAgo,
        isIncome: true,
        customerName: 'তারেক আজিজ',
        statusLabel: 'পরিশোধ',
      ),
      ExpenseModel(
        id: 't2',
        description: '04:30 PM · রিফাত হাসান',
        amount: 2500,
        date: twoDaysAgo,
        isIncome: true,
        customerName: 'রিফাত হাসান',
        statusLabel: 'পরিশোধ',
      ),
      ExpenseModel(
        id: 't3',
        description: '10:30 PM · আরিফ মাহমুদ',
        amount: 1000,
        date: twoDaysAgo,
        isIncome: true,
        customerName: 'আরিফ মাহমুদ',
        statusLabel: 'অগ্রিম',
      ),
      ExpenseModel(
        id: 't4',
        description: 'ফ্লাডলাইট বাল্ব প্রতিস্থাপন',
        amount: 600,
        date: twoDaysAgo,
        isIncome: false,
      ),

      // --- 3 Days Ago Entries ---
      ExpenseModel(
        id: 'th1',
        description: '06:00 PM · সাব্বির খান',
        amount: 3000,
        date: threeDaysAgo,
        isIncome: true,
        customerName: 'সাব্বির খান',
        statusLabel: 'পরিশোধ',
      ),
      ExpenseModel(
        id: 'th2',
        description: '07:30 PM · জাহিদ হাসান',
        amount: 2500,
        date: threeDaysAgo,
        isIncome: true,
        customerName: 'জাহিদ হাসান',
        statusLabel: 'পরিশোধ',
      ),
      ExpenseModel(
        id: 'th3',
        description: 'পরিচ্ছন্নতা কর্মী মজুরি',
        amount: 400,
        date: threeDaysAgo,
        isIncome: false,
      ),
    ]);

    _quickOptions.addAll([
      // Expense chips
      const QuickOptionModel(id: 'q1', name: 'বিদ্যুৎ বিল', defaultAmount: 500, isIncome: false),
      const QuickOptionModel(id: 'q2', name: 'পরিষ্কার', defaultAmount: 300, isIncome: false),
      const QuickOptionModel(id: 'q3', name: 'পানি', defaultAmount: 200, isIncome: false),
      const QuickOptionModel(id: 'q4', name: 'মেরামত', defaultAmount: 1000, isIncome: false),
      const QuickOptionModel(id: 'q5', name: 'বাল্ব / লাইট', defaultAmount: 150, isIncome: false),
      // Income chips
      const QuickOptionModel(id: 'q6', name: 'ক্যান্টিন', defaultAmount: 300, isIncome: true),
      const QuickOptionModel(id: 'q7', name: 'জার্সি ভাড়া', defaultAmount: 200, isIncome: true),
      const QuickOptionModel(id: 'q8', name: 'বল ভাড়া', defaultAmount: 100, isIncome: true),
      const QuickOptionModel(id: 'q9', name: 'পার্কিং', defaultAmount: 50, isIncome: true),
      const QuickOptionModel(id: 'q10', name: 'বিজ্ঞাপন', defaultAmount: 1000, isIncome: true),
    ]);
  }

  List<ExpenseModel> getEntriesForDate(DateTime date) {
    return _entries.where((e) => AppDateUtils.isSameDay(e.date, date)).toList();
  }

  List<QuickOptionModel> getQuickOptions({required bool isIncome}) {
    return _quickOptions.where((q) => q.isIncome == isIncome).toList();
  }

  void addEntry(ExpenseModel entry) {
    _entries.add(entry);
  }

  void addQuickOption(QuickOptionModel option) {
    _quickOptions.add(option);
  }

  void deleteQuickOption(String id) {
    _quickOptions.removeWhere((q) => q.id == id);
  }
}
