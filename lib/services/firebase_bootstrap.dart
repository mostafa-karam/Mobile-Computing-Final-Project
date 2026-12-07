import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';

/// Initializes Firebase safely without crashing when `lib/firebase_options.dart`
/// still contains the credential-free placeholder before `flutterfire configure`
/// has been executed.
class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool _initialized = false;
  static String? _initError;

  static bool get isFirebaseReady => _initialized;
  static String? get initError => _initError;

  static Future<bool> initialize() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      _initialized = true;
      _initError = null;
      return true;
    } on StateError catch (e) {
      // Expected when placeholder DefaultFirebaseOptions is still in place.
      _initialized = false;
      _initError = e.message;
      return false;
    } catch (e, stack) {
      debugPrint('Firebase initialization failed: $e\n$stack');
      _initialized = false;
      _initError = 'Firebase initialization failed: $e';
      return false;
    }
  }
}
