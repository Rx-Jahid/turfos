import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_service.dart';

class StorageService {
  StorageService._();

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static bool _isAuthenticating = false;

  static void setAuthenticating(bool val) => _isAuthenticating = val;

  static bool get isLoggedIn {
    if (FirebaseService.isConfigured) {
      if (_isAuthenticating) return false;
      return FirebaseService.auth.currentUser != null;
    }
    return _prefs?.getBool('is_logged_in') ?? false;
  }

  static Future<void> setLoggedIn(bool val) async =>
      _prefs?.setBool('is_logged_in', val);

  static String get userName =>
      _prefs?.getString('user_name') ?? 'ব্যবহারকারী';

  static String get userRole =>
      _prefs?.getString('user_role') ?? 'supervisor';

  static Future<void> setUserProfile({
    required String name,
    required String role,
  }) async {
    await _prefs?.setString('user_name', name);
    await _prefs?.setString('user_role', role);
  }

  static Future<void> clearSession() async {
    await _prefs?.remove('is_logged_in');
    await _prefs?.remove('user_name');
    await _prefs?.remove('user_role');
  }
}
