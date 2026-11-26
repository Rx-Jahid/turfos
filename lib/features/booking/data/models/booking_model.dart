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
    );
  }
}
