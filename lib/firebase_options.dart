import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Environment-injected Firebase configuration options.
///
/// No Firebase API keys or app IDs are stored in tracked source files.
/// Provide values at build/run time using:
///   flutter run -d chrome --dart-define-from-file=firebase_env.json
///
/// Or replace this file locally via `flutterfire configure`.
class DefaultFirebaseOptions {
  DefaultFirebaseOptions._();

  static const String _projectId =
      String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const String _messagingSenderId =
      String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  static const String _authDomain =
      String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
  static const String _databaseUrl =
      String.fromEnvironment('FIREBASE_DATABASE_URL');
  static const String _storageBucket =
      String.fromEnvironment('FIREBASE_STORAGE_BUCKET');

  static const String _webApiKey =
      String.fromEnvironment('FIREBASE_WEB_API_KEY');
  static const String _webAppId =
      String.fromEnvironment('FIREBASE_WEB_APP_ID');

  static const String _androidApiKey =
      String.fromEnvironment('FIREBASE_ANDROID_API_KEY');
  static const String _androidAppId =
      String.fromEnvironment('FIREBASE_ANDROID_APP_ID');

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return _requireConfigured(web, _webApiKey, _webAppId);
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return _requireConfigured(android, _androidApiKey, _androidAppId);
      case TargetPlatform.windows:
        return _requireConfigured(windows, _webApiKey, _webAppId);
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for this platform.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static FirebaseOptions _requireConfigured(
    FirebaseOptions options,
    String apiKey,
    String appId,
  ) {
    if (_projectId.isEmpty || apiKey.isEmpty || appId.isEmpty) {
      throw StateError(
        'Firebase config not provided. Run with '
        '--dart-define-from-file=firebase_env.json (see firebase_env.example.json).',
      );
    }
    return options;
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: _webApiKey,
    appId: _webAppId,
    messagingSenderId: _messagingSenderId,
    projectId: _projectId,
    authDomain: _authDomain,
    databaseURL: _databaseUrl,
    storageBucket: _storageBucket,
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: _androidApiKey,
    appId: _androidAppId,
    messagingSenderId: _messagingSenderId,
    projectId: _projectId,
    databaseURL: _databaseUrl,
    storageBucket: _storageBucket,
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: _webApiKey,
    appId: _webAppId,
    messagingSenderId: _messagingSenderId,
    projectId: _projectId,
    authDomain: _authDomain,
    databaseURL: _databaseUrl,
    storageBucket: _storageBucket,
  );
}
