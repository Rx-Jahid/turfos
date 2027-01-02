import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Central Firebase initialization & Firestore collection references.
/// Safely handles pre-configuration state so local/offline UI & tests
/// continue running without crashing until `flutterfire configure` is executed.
class FirebaseService {
  FirebaseService._();

  static bool _initialized = false;
  static bool get isConfigured => _initialized;

  // Single-Turf Firestore Collection Names
  static const String bookingsCollection = 'bookings';
  static const String accountsCollection = 'accounts_entries';
  static const String customersCollection = 'customers';
  static const String usersCollection = 'users';
  static const String rewardsCollection = 'rewards';
  static const String configCollection = 'turf_config';
  static const String notificationsCollection = 'notifications';

  static FirebaseAuth get auth => FirebaseAuth.instance;
  static FirebaseFirestore get firestore => FirebaseFirestore.instance;

  /// Initializes Firebase if native/FlutterFire configuration is present.
  /// After running `flutterfire configure`, pass `options: DefaultFirebaseOptions.currentPlatform`
  /// in `main.dart` or here.
  static Future<void> init({FirebaseOptions? options}) async {
    try {
      if (Firebase.apps.isEmpty) {
        if (options != null) {
          await Firebase.initializeApp(options: options);
        } else {
          await Firebase.initializeApp();
        }
      }
      _initialized = true;
      // Wait briefly for Firebase Auth to restore persisted session before routing
      try {
        await auth.authStateChanges().first.timeout(
              const Duration(seconds: 3),
              onTimeout: () => auth.currentUser,
            );
      } catch (_) {}
    } catch (e) {
      // Safe fallback when google-services.json / firebase_options.dart is not yet added
      _initialized = false;
      debugPrint('Firebase not yet configured (running in local mode): $e');
    }
  }
}
