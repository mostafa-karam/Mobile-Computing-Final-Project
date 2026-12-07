import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';

/// Initializes Firebase safely without crashing when `firebase_options.dart`
/// has not yet been populated by `flutterfire configure`.
class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool _initialized = false;
  static String? _initError;

  static bool get isFirebaseReady => _initialized;
  static String? get initError => _initError;

  static Future<bool> initialize() async {
    if (!DefaultFirebaseOptions.isConfigured) {
      _initialized = false;
      _initError =
          'Firebase project credentials are not configured yet. Run "flutterfire configure" (see docs/FIREBASE_SETUP.md).';
      return false;
    }

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      _initialized = true;
      _initError = null;
      return true;
    } catch (e, stack) {
      debugPrint('Firebase initialization failed: $e\n$stack');
      _initialized = false;
      _initError = 'Firebase initialization failed: $e';
      return false;
    }
  }
}
