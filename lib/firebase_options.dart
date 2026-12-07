import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

/// Placeholder Firebase configuration file.
///
/// Replace this file by running:
///   flutterfire configure
///
/// No real credentials or API keys are committed to version control.
class DefaultFirebaseOptions {
  DefaultFirebaseOptions._();

  /// Set to `true` automatically once real [FirebaseOptions] are generated
  /// via `flutterfire configure`.
  static const bool isConfigured = false;

  static FirebaseOptions get currentPlatform {
    throw StateError(
      'Firebase is not configured yet. Run `flutterfire configure` to generate '
      'lib/firebase_options.dart with your Firebase project credentials.',
    );
  }
}
