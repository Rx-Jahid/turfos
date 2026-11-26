class ExpenseModel {
  final String id;
  final String description;
  final double amount;
  final DateTime date;
  final bool isIncome;
  final String? customerName;
  final String? statusLabel;

  const ExpenseModel({
    required this.id,
    required this.description,
    required this.amount,
    required this.date,
    required this.isIncome,
    this.customerName,
    this.statusLabel,
  });
}
