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
}
