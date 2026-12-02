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

  bool get isAdmin => role == UserRole.admin;
  bool get isManagerOrAdmin =>
      role == UserRole.admin || role == UserRole.manager;
  bool get hasBookingPermission => isAdmin || canAddEditBooking;
  bool get hasReportsPermission => isAdmin || canViewReports;
  bool get hasDiscountPermission => isAdmin || canGiveDiscount;

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'userId': userId,
      'role': role.name,
      'turfName': turfName,
      'canAddEditBooking': canAddEditBooking,
      'canViewReports': canViewReports,
      'canGiveDiscount': canGiveDiscount,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String docId) {
    final rawRole = (map['role'] as String? ?? '').trim().toLowerCase();
    return UserModel(
      id: docId,
      name: (map['name'] as String? ?? '').trim(),
      phone: (map['phone'] as String? ?? '').trim(),
      userId: (map['userId'] as String? ?? map['email'] as String? ?? '').trim(),
      role: UserRole.values.firstWhere(
        (e) => e.name == rawRole,
        orElse: () => UserRole.supervisor,
      ),
      turfName: map['turfName'] as String? ?? 'Sabdi Bhai Bhai Turf Zone',
      canAddEditBooking: map['canAddEditBooking'] as bool? ?? true,
      canViewReports: map['canViewReports'] as bool? ?? true,
      canGiveDiscount: map['canGiveDiscount'] as bool? ?? false,
    );
  }
}
