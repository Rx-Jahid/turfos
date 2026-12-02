import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/enums/booking_status.dart';
import '../../../../core/enums/discount_type.dart';

class BookingModel {
  final String id;
  final int slotIndex;
  final DateTime date;
  final String startTime;
  final String endTime;
  final double slotPrice;
  final BookingStatus status;
  final String customerName;
  final String customerPhone;
  final String customerAddress;
  final DiscountType discountType;
  final double discountValue;
  final double discountAmount;
  final double payable;
  final double advance;
  final double due;
  final String? note;
  final String bookedByName;
  final String bookedByUserId;

  const BookingModel({
    required this.id,
    required this.slotIndex,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.slotPrice,
    required this.status,
    required this.customerName,
    required this.customerPhone,
    this.customerAddress = '',
    this.discountType = DiscountType.percentage,
    this.discountValue = 0,
    this.discountAmount = 0,
    required this.payable,
    required this.advance,
    required this.due,
    this.note,
    this.bookedByName = '',
    this.bookedByUserId = '',
  });

  BookingModel copyWith({
    String? customerName,
    String? customerPhone,
    String? customerAddress,
    BookingStatus? status,
    DiscountType? discountType,
    double? discountValue,
    double? discountAmount,
    double? payable,
    double? advance,
    double? due,
    String? note,
    String? bookedByName,
    String? bookedByUserId,
  }) {
    return BookingModel(
      id: id,
      slotIndex: slotIndex,
      date: date,
      startTime: startTime,
      endTime: endTime,
      slotPrice: slotPrice,
      status: status ?? this.status,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerAddress: customerAddress ?? this.customerAddress,
      discountType: discountType ?? this.discountType,
      discountValue: discountValue ?? this.discountValue,
      discountAmount: discountAmount ?? this.discountAmount,
      payable: payable ?? this.payable,
      advance: advance ?? this.advance,
      due: due ?? this.due,
      note: note ?? this.note,
      bookedByName: bookedByName ?? this.bookedByName,
      bookedByUserId: bookedByUserId ?? this.bookedByUserId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'slotIndex': slotIndex,
      'date': Timestamp.fromDate(date),
      'dateKey':
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
      'startTime': startTime,
      'endTime': endTime,
      'slotPrice': slotPrice,
      'status': status.name,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'customerAddress': customerAddress,
      'discountType': discountType.name,
      'discountValue': discountValue,
      'discountAmount': discountAmount,
      'payable': payable,
      'advance': advance,
      'due': due,
      'note': note,
      'bookedByName': bookedByName,
      'bookedByUserId': bookedByUserId,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory BookingModel.fromMap(Map<String, dynamic> map, String docId) {
    final rawDate = map['date'];
    final DateTime parsedDate = rawDate is Timestamp
        ? rawDate.toDate()
        : DateTime.tryParse(rawDate?.toString() ?? '') ?? DateTime.now();

    return BookingModel(
      id: docId,
      slotIndex: (map['slotIndex'] as num?)?.toInt() ?? 0,
      date: parsedDate,
      startTime: map['startTime'] as String? ?? '',
      endTime: map['endTime'] as String? ?? '',
      slotPrice: (map['slotPrice'] as num?)?.toDouble() ?? 0,
      status: BookingStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => BookingStatus.hold,
      ),
      customerName: map['customerName'] as String? ?? '',
      customerPhone: map['customerPhone'] as String? ?? '',
      customerAddress: map['customerAddress'] as String? ?? '',
      discountType: DiscountType.values.firstWhere(
        (e) => e.name == map['discountType'],
        orElse: () => DiscountType.percentage,
      ),
      discountValue: (map['discountValue'] as num?)?.toDouble() ?? 0,
      discountAmount: (map['discountAmount'] as num?)?.toDouble() ?? 0,
      payable: (map['payable'] as num?)?.toDouble() ?? 0,
      advance: (map['advance'] as num?)?.toDouble() ?? 0,
      due: (map['due'] as num?)?.toDouble() ?? 0,
      note: map['note'] as String?,
      bookedByName: map['bookedByName'] as String? ?? '',
      bookedByUserId: map['bookedByUserId'] as String? ?? '',
    );
  }
}
