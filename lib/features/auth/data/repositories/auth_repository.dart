import '../../../../core/enums/user_role.dart';
import '../models/user_model.dart';

class AuthRepository {
  final UserModel _currentUser = const UserModel(
    id: 'u1',
    name: 'আব্দুল আজিজ',
    phone: '01711-000000',
    userId: 'admin',
    role: UserRole.admin,
    turfName: 'Sabdi Bhai Bhai Turf Zone',
    canAddEditBooking: true,
    canViewReports: true,
    canGiveDiscount: true,
  );

  final List<UserModel> _teamMembers = [
    const UserModel(
      id: 'm1',
      name: 'করিম উদ্দিন',
      phone: '01811-111111',
      userId: 'karim01',
      role: UserRole.manager,
      turfName: 'Sabdi Bhai Bhai Turf Zone',
      canAddEditBooking: true,
      canViewReports: true,
      canGiveDiscount: false,
    ),
    const UserModel(
      id: 's1',
      name: 'আরিফ হোসেন',
      phone: '01911-222222',
      userId: 'arif01',
      role: UserRole.supervisor,
      turfName: 'Sabdi Bhai Bhai Turf Zone',
      canAddEditBooking: true,
      canViewReports: false,
      canGiveDiscount: false,
    ),
    const UserModel(
      id: 's2',
      name: 'নাসির আহমেদ',
      phone: '01611-333333',
      userId: 'nasir01',
      role: UserRole.supervisor,
      turfName: 'Sabdi Bhai Bhai Turf Zone',
      canAddEditBooking: true,
      canViewReports: false,
      canGiveDiscount: false,
    ),
  ];

  UserModel get currentUser => _currentUser;
  List<UserModel> get teamMembers => List.unmodifiable(_teamMembers);

  Future<bool> login(String id, String password) async {
    return true;
  }

  Future<void> addTeamMember(UserModel user) async {
    _teamMembers.add(user);
  }
}
