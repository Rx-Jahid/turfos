import 'package:cloud_firestore/cloud_firestore.dart';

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

  Map<String, dynamic> toMap() {
    return {
      'description': description,
      'amount': amount,
      'date': Timestamp.fromDate(date),
      'dateKey':
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
      'isIncome': isIncome,
      'customerName': customerName,
      'statusLabel': statusLabel,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map, String docId) {
    final rawDate = map['date'];
    final DateTime parsedDate = rawDate is Timestamp
        ? rawDate.toDate()
        : DateTime.tryParse(rawDate?.toString() ?? '') ?? DateTime.now();

    return ExpenseModel(
      id: docId,
      description: map['description'] as String? ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      date: parsedDate,
      isIncome: map['isIncome'] as bool? ?? false,
      customerName: map['customerName'] as String?,
      statusLabel: map['statusLabel'] as String?,
    );
  }
}
