import '../../../../core/enums/user_role.dart';

class UserModel {
  final String id;
  final String name;
  final String phone;
  final String userId;
  final UserRole role;
  final String turfName;
  final bool canAddEditBooking;
  final bool canViewReports;
  final bool canGiveDiscount;

  const UserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.userId,
    required this.role,
    required this.turfName,
    this.canAddEditBooking = true,
    this.canViewReports = true,
    this.canGiveDiscount = false,
  });
}
