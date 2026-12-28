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
  final bool isBlocked;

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
    this.isBlocked = false,
  });

  bool get isAdmin => role == UserRole.admin;
  bool get isManagerOrAdmin =>
      role == UserRole.admin || role == UserRole.manager;
  bool get hasBookingPermission => !isBlocked && (isAdmin || canAddEditBooking);
  bool get hasReportsPermission => !isBlocked && (isAdmin || canViewReports);
  bool get hasDiscountPermission => !isBlocked && (isAdmin || canGiveDiscount);

  UserModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? userId,
    UserRole? role,
    String? turfName,
    bool? canAddEditBooking,
    bool? canViewReports,
    bool? canGiveDiscount,
    bool? isBlocked,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      userId: userId ?? this.userId,
      role: role ?? this.role,
      turfName: turfName ?? this.turfName,
      canAddEditBooking: canAddEditBooking ?? this.canAddEditBooking,
      canViewReports: canViewReports ?? this.canViewReports,
      canGiveDiscount: canGiveDiscount ?? this.canGiveDiscount,
      isBlocked: isBlocked ?? this.isBlocked,
    );
  }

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
      'isBlocked': isBlocked,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String docId) {
    final rawRole = (map['role'] as String? ?? '').trim().toLowerCase();
    final UserRole parsedRole;
    if (rawRole == 'admin' ||
        rawRole == 'অ্যাডমিন' ||
        rawRole == 'owner' ||
        rawRole == 'superadmin') {
      parsedRole = UserRole.admin;
    } else if (rawRole == 'manager' || rawRole == 'ম্যানেজার') {
      parsedRole = UserRole.manager;
    } else {
      parsedRole = UserRole.values.firstWhere(
        (e) => e.name == rawRole,
        orElse: () => UserRole.supervisor,
      );
    }
    return UserModel(
      id: docId,
      name: (map['name'] as String? ?? '').trim(),
      phone: (map['phone'] as String? ?? '').trim(),
      userId: (map['userId'] as String? ?? map['email'] as String? ?? '').trim(),
      role: parsedRole,
      turfName: map['turfName'] as String? ?? 'Sabdi Bhai Bhai Turf Zone',
      canAddEditBooking: map['canAddEditBooking'] as bool? ?? true,
      canViewReports: map['canViewReports'] as bool? ?? true,
      canGiveDiscount: map['canGiveDiscount'] as bool? ?? false,
      isBlocked: map['isBlocked'] as bool? ?? false,
    );
  }
}
