import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../../../core/enums/user_role.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/services/notification_service.dart';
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
    StorageService.setAuthenticating(true);
    try {
      final cred = await FirebaseService.auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Sync user profile from Firestore `users` collection and enforce block/delete
      UserModel? matchedUser;
      bool hasUsersInFirestore = false;
      try {
        final uid = cred.user?.uid;
        final extractedId = _extractUserId(cred.user?.email ?? email);
        final emailLocalPart =
            email.contains('@') ? email.split('@').first.toLowerCase() : '';
        final snap = await FirebaseService.firestore
            .collection(FirebaseService.usersCollection)
            .get();
        hasUsersInFirestore = snap.docs.isNotEmpty;

        for (final doc in snap.docs) {
          final user = UserModel.fromMap(doc.data(), doc.id);
          final memberId = user.userId.trim().toLowerCase();
          if (memberId == extractedId.toLowerCase() ||
              memberId == email.toLowerCase() ||
              (emailLocalPart.isNotEmpty && memberId == emailLocalPart) ||
              (uid != null && user.id == uid)) {
            matchedUser = user;
            break;
          }
        }

        if (matchedUser != null) {
          if (matchedUser.isBlocked) {
            await FirebaseService.auth.signOut();
            await StorageService.clearSession();
            throw Exception('আপনার অ্যাকাউন্টটি অ্যাডমিন দ্বারা ব্লক করা হয়েছে।');
          }
          if (uid != null && matchedUser.id != uid) {
            final migrated = matchedUser.copyWith(id: uid);
            await FirebaseService.firestore
                .collection(FirebaseService.usersCollection)
                .doc(uid)
                .set(migrated.toMap());
            matchedUser = migrated;
          }
          _teamMembers.removeWhere((m) => m.id == matchedUser!.id);
          _teamMembers.add(matchedUser);
          await StorageService.setUserProfile(
            name: matchedUser.name,
            role: matchedUser.role.name,
          );
        } else if (hasUsersInFirestore &&
            extractedId.toLowerCase() != 'admin' &&
            emailLocalPart != 'admin') {
          await FirebaseService.auth.signOut();
          await StorageService.clearSession();
          throw Exception('এই অ্যাকাউন্টটি মুছে ফেলা হয়েছে বা অনুমোদিত নয়।');
        } else if (uid != null) {
          final adminUser = UserModel(
            id: uid,
            name: (cred.user?.displayName != null &&
                    cred.user!.displayName!.isNotEmpty)
                ? cred.user!.displayName!
                : 'অ্যাডমিন',
            phone: cred.user?.phoneNumber ?? '',
            userId: extractedId.isNotEmpty ? extractedId : 'admin',
            role: UserRole.admin,
            turfName: 'Sabdi Bhai Bhai Turf Zone',
          );
          await FirebaseService.firestore
              .collection(FirebaseService.usersCollection)
              .doc(uid)
              .set(adminUser.toMap());
          _teamMembers.removeWhere((m) => m.id == uid);
          _teamMembers.add(adminUser);
          await StorageService.setUserProfile(
            name: adminUser.name,
            role: adminUser.role.name,
          );
        }
      } catch (e) {
        if (e is Exception &&
            (e.toString().contains('ব্লক') || e.toString().contains('মুছে'))) {
          rethrow;
        }
      }

      await StorageService.setLoggedIn(true);
      await NotificationService.registerCurrentUserToken();
      return true;
    } finally {
      StorageService.setAuthenticating(false);
    }
  }

  Future<void> logout() async {
    await NotificationService.unregisterCurrentUserToken();
    await StorageService.clearSession();
    if (FirebaseService.isConfigured) {
      await FirebaseService.auth.signOut();
    }
  }

  Future<void> addTeamMember(UserModel user, {String? password}) async {
    UserModel savedUser = user;
    if (FirebaseService.isConfigured) {
      String? authUid;
      if (password != null && password.length >= 6) {
        FirebaseApp? secondaryApp;
        try {
          secondaryApp = await Firebase.initializeApp(
            name: 'memberCreator_${DateTime.now().millisecondsSinceEpoch}',
            options: Firebase.app().options,
          );
          final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);
          final cred = await secondaryAuth.createUserWithEmailAndPassword(
            email: _toAuthEmail(user.userId),
            password: password,
          );
          authUid = cred.user?.uid;
          await secondaryAuth.signOut();
        } finally {
          await secondaryApp?.delete();
        }
      }

      if (authUid != null && authUid.isNotEmpty) {
        savedUser = user.copyWith(id: authUid);
      }

      await FirebaseService.firestore
          .collection(FirebaseService.usersCollection)
          .doc(savedUser.id)
          .set(savedUser.toMap());
    }
    _teamMembers.removeWhere((m) => m.id == savedUser.id);
    _teamMembers.add(savedUser);
  }

  Future<void> updateTeamMember(UserModel user) async {
    final idx = _teamMembers.indexWhere((m) => m.id == user.id);
    if (idx >= 0) {
      _teamMembers[idx] = user;
    }
    if (FirebaseService.isConfigured) {
      await FirebaseService.firestore
          .collection(FirebaseService.usersCollection)
          .doc(user.id)
          .set(user.toMap());
    }
  }

  Future<void> setMemberBlocked(String id, bool isBlocked) async {
    final idx = _teamMembers.indexWhere((m) => m.id == id);
    if (idx >= 0) {
      _teamMembers[idx] = _teamMembers[idx].copyWith(isBlocked: isBlocked);
    }
    if (FirebaseService.isConfigured) {
      await FirebaseService.firestore
          .collection(FirebaseService.usersCollection)
          .doc(id)
          .update({'isBlocked': isBlocked});
    }
  }

  Future<void> deleteTeamMember(String id) async {
    if (FirebaseService.isConfigured) {
      await FirebaseService.firestore
          .collection(FirebaseService.usersCollection)
          .doc(id)
          .delete();
    }
    _teamMembers.removeWhere((m) => m.id == id);
  }

  Future<void> changeOwnPassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (!FirebaseService.isConfigured) return;
    final user = FirebaseService.auth.currentUser;
    if (user == null || user.email == null) {
      throw Exception('ব্যবহারকারী লগইন অবস্থায় নেই');
    }
    final cred = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(cred);
    await user.updatePassword(newPassword);
  }

  Future<void> changeMemberPassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    if (!FirebaseService.isConfigured) return;
    FirebaseApp? secondaryApp;
    try {
      secondaryApp = await Firebase.initializeApp(
        name: 'pwdChanger_${DateTime.now().millisecondsSinceEpoch}',
        options: Firebase.app().options,
      );
      final auth = FirebaseAuth.instanceFor(app: secondaryApp);
      final cred = await auth.signInWithEmailAndPassword(
        email: _toAuthEmail(userId),
        password: currentPassword,
      );
      await cred.user?.updatePassword(newPassword);
      await auth.signOut();
    } finally {
      await secondaryApp?.delete();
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
