import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  StorageService._();

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static bool get isLoggedIn => _prefs?.getBool('is_logged_in') ?? true; // default logged in for prototype demo
  static Future<void> setLoggedIn(bool val) async => _prefs?.setBool('is_logged_in', val);

  static String get userName => _prefs?.getString('user_name') ?? 'আব্দুল আজিজ';
  static String get userRole => _prefs?.getString('user_role') ?? 'admin';
}
