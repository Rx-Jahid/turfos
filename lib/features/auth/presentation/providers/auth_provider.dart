import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/firebase_service.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authStateProvider = StreamProvider<User?>((ref) {
  if (!FirebaseService.isConfigured) {
    return Stream.value(null);
  }
  return FirebaseService.auth.authStateChanges();
});

final currentUserProvider = Provider<UserModel>((ref) {
  ref.watch(authStateProvider);
  final repo = ref.watch(authRepositoryProvider);
  final members = ref.watch(teamMembersProvider);
  return repo.resolveCurrentUser(members);
});

final teamLoadingProvider = StateProvider<bool>((ref) {
  return FirebaseService.isConfigured;
});

final teamMembersProvider =
    StateNotifierProvider<TeamMembersNotifier, List<UserModel>>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return TeamMembersNotifier(ref, repo);
});

class TeamMembersNotifier extends StateNotifier<List<UserModel>> {
  final Ref _ref;
  final AuthRepository _repo;
  StreamSubscription<List<UserModel>>? _sub;

  TeamMembersNotifier(this._ref, this._repo) : super(_repo.teamMembers) {
    _sub = _repo.watchTeamMembers().listen(
      (members) {
        if (mounted) {
          state = members;
          Future.microtask(() {
            _ref.read(teamLoadingProvider.notifier).state = false;
          });
        }
      },
      onError: (_) {
        Future.microtask(() {
          _ref.read(teamLoadingProvider.notifier).state = false;
        });
      },
    );
  }

  Future<void> addMember(UserModel user, {String? password}) async {
    await _repo.addTeamMember(user, password: password);
    if (mounted) {
      state = _repo.teamMembers;
    }
  }

  Future<void> updateMember(UserModel user) async {
    await _repo.updateTeamMember(user);
    if (mounted) {
      state = _repo.teamMembers;
    }
  }

  Future<void> setMemberBlocked(String id, bool isBlocked) async {
    await _repo.setMemberBlocked(id, isBlocked);
    if (mounted) {
      state = _repo.teamMembers;
    }
  }

  Future<void> deleteMember(String id) async {
    await _repo.deleteTeamMember(id);
    if (mounted) {
      state = _repo.teamMembers;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
