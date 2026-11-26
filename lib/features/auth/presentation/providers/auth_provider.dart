import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final currentUserProvider = StateProvider<UserModel>((ref) {
  return ref.watch(authRepositoryProvider).currentUser;
});

final teamMembersProvider = StateProvider<List<UserModel>>((ref) {
  return ref.watch(authRepositoryProvider).teamMembers;
});
