import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../../../core/enums/user_role.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/services/storage_service.dart';
import '../models/user_model.dart';

class AuthRepository {
  final List<UserModel> _teamMembers = [];

  List<UserModel> get teamMembers => List.unmodifiable(_teamMembers);

  String _toAuthEmail(String idOrEmail) {
    final trimmed = idOrEmail.trim();
    if (trimmed.contains('@')) return trimmed;
    return '$trimmed@sbbturfzone.app';
  }

  String _extractUserId(String? email) {
    if (email == null || email.isEmpty) return '';
    if (email.endsWith('@sbbturfzone.app')) {
      return email.replaceFirst('@sbbturfzone.app', '');
    }
    return email;
  }

  UserModel resolveCurrentUser(List<UserModel> members) {
    if (!FirebaseService.isConfigured) {
      return UserModel(
        id: '',
        name: StorageService.userName,
        phone: '',
        userId: '',
        role: UserRole.values.firstWhere(
          (r) => r.name == StorageService.userRole,
          orElse: () => UserRole.supervisor,
        ),
        turfName: 'Sabdi Bhai Bhai Turf Zone',
      );
    }

    final fbUser = FirebaseService.auth.currentUser;
    if (fbUser == null) {
      return const UserModel(
        id: '',
        name: 'ব্যবহারকারী',
        phone: '',
        userId: '',
        role: UserRole.supervisor,
        turfName: 'Sabdi Bhai Bhai Turf Zone',
      );
    }

    final email = fbUser.email ?? '';
    final extractedId = _extractUserId(email);
    final emailLocalPart =
        email.contains('@') ? email.split('@').first.toLowerCase() : '';

    for (final member in members) {
      final memberId = member.userId.trim().toLowerCase();
      if (memberId == extractedId.toLowerCase() ||
          memberId == email.toLowerCase() ||
          (emailLocalPart.isNotEmpty && memberId == emailLocalPart) ||
          member.id == fbUser.uid) {
        return member;
      }
    }

    final hasAnyAdminInTeam = members.any((m) => m.role == UserRole.admin);
    final isAdminFallback = members.isEmpty ||
        !hasAnyAdminInTeam ||
        extractedId.toLowerCase() == 'admin' ||
        emailLocalPart == 'admin' ||
        StorageService.userRole == UserRole.admin.name;

    return UserModel(
      id: fbUser.uid,
      name: (fbUser.displayName != null && fbUser.displayName!.isNotEmpty)
          ? fbUser.displayName!
          : (extractedId.isNotEmpty ? extractedId : 'অ্যাডমিন'),
      phone: fbUser.phoneNumber ?? '',
      userId: extractedId,
      role: isAdminFallback ? UserRole.admin : UserRole.supervisor,
      turfName: 'Sabdi Bhai Bhai Turf Zone',
    );
  }

  Future<bool> login(String id, String password) async {
    if (!FirebaseService.isConfigured) {
      await StorageService.setLoggedIn(true);
      return true;
    }
    final trimmed = id.trim();
    final email = _toAuthEmail(trimmed);
    final cred = await FirebaseService.auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    await StorageService.setLoggedIn(true);

    // Sync user profile from Firestore `users` collection if present
    try {
      final uid = cred.user?.uid;
      final extractedId = _extractUserId(cred.user?.email ?? email);
      final snap = await FirebaseService.firestore
          .collection(FirebaseService.usersCollection)
          .get();
      for (final doc in snap.docs) {
        final user = UserModel.fromMap(doc.data(), doc.id);
        final memberId = user.userId.trim().toLowerCase();
        if (memberId == extractedId.toLowerCase() ||
            memberId == email.toLowerCase() ||
            (uid != null && user.id == uid)) {
          _teamMembers.removeWhere((m) => m.id == user.id);
          _teamMembers.add(user);
          await StorageService.setUserProfile(
            name: user.name,
            role: user.role.name,
          );
          break;
        }
      }
    } catch (_) {
      // Non-fatal: stream will still sync teamMembers
    }
    return true;
  }

  Future<void> logout() async {
    await StorageService.clearSession();
    if (FirebaseService.isConfigured) {
      await FirebaseService.auth.signOut();
    }
  }

  Future<void> addTeamMember(UserModel user, {String? password}) async {
    _teamMembers.add(user);
    if (FirebaseService.isConfigured) {
      await FirebaseService.firestore
          .collection(FirebaseService.usersCollection)
          .doc(user.id)
          .set(user.toMap());

      if (password != null && password.length >= 6) {
        FirebaseApp? secondaryApp;
        try {
          secondaryApp = await Firebase.initializeApp(
            name: 'memberCreator_${DateTime.now().millisecondsSinceEpoch}',
            options: Firebase.app().options,
          );
          await FirebaseAuth.instanceFor(app: secondaryApp)
              .createUserWithEmailAndPassword(
            email: _toAuthEmail(user.userId),
            password: password,
          );
        } finally {
          await secondaryApp?.delete();
        }
      }
    }
  }

  Stream<List<UserModel>> watchTeamMembers() {
    if (!FirebaseService.isConfigured) {
      return Stream.value(List.unmodifiable(_teamMembers));
    }
    return FirebaseService.firestore
        .collection(FirebaseService.usersCollection)
        .snapshots()
        .map((snap) {
      _teamMembers
        ..clear()
        ..addAll(snap.docs.map((d) => UserModel.fromMap(d.data(), d.id)));
      return List.unmodifiable(_teamMembers);
    });
  }
}
