class CustomerModel {
  final String id;
  final String name;
  final String phone;
  final int totalBookings;
  final double totalPaid;
  final double totalDiscount;
  final int discountBookingsCount;
  final double due;
  final int rank;
  final bool isRegular;

  const CustomerModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.totalBookings,
    required this.totalPaid,
    this.totalDiscount = 0,
    this.discountBookingsCount = 0,
    this.due = 0,
    required this.rank,
    this.isRegular = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'totalBookings': totalBookings,
      'totalPaid': totalPaid,
      'totalDiscount': totalDiscount,
      'discountBookingsCount': discountBookingsCount,
      'due': due,
      'rank': rank,
      'isRegular': isRegular,
    };
  }

  factory CustomerModel.fromMap(Map<String, dynamic> map, String docId) {
    return CustomerModel(
      id: docId,
      name: map['name'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      totalBookings: (map['totalBookings'] as num?)?.toInt() ?? 0,
      totalPaid: (map['totalPaid'] as num?)?.toDouble() ?? 0,
      totalDiscount: (map['totalDiscount'] as num?)?.toDouble() ?? 0,
      discountBookingsCount:
          (map['discountBookingsCount'] as num?)?.toInt() ?? 0,
      due: (map['due'] as num?)?.toDouble() ?? 0,
      rank: (map['rank'] as num?)?.toInt() ?? 0,
      isRegular: map['isRegular'] as bool? ?? true,
    );
  }
}
