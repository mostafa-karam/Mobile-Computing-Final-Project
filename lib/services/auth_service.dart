import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

/// Lightweight representation of an authenticated session user.
class AuthUser {
  const AuthUser({
    required this.uid,
    required this.email,
    this.displayName = '',
  });

  final String uid;
  final String email;
  final String displayName;
}

/// Domain exception carrying a user-friendly authentication error message.
class AppAuthException implements Exception {
  const AppAuthException(this.message, {this.code = 'unknown'});

  final String message;
  final String code;

  @override
  String toString() => message;
}

/// Contract for authentication operations, enabling testability and clean
/// separation between FirebaseAuth and local preview/test doubles.
abstract class AuthService {
  AuthUser? get currentUser;
  Stream<AuthUser?> authStateChanges();

  Future<AuthUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<AuthUser> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
  });

  Future<void> signOut();
}

/// Production authentication service backed by [FirebaseAuth].
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? firebaseAuth})
      : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _firebaseAuth;

  @override
  AuthUser? get currentUser => _mapUser(_firebaseAuth.currentUser);

  @override
  Stream<AuthUser?> authStateChanges() {
    return _firebaseAuth.authStateChanges().map(_mapUser);
  }

  @override
  Future<AuthUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = _mapUser(credential.user);
      if (user == null) {
        throw const AppAuthException('Sign-in succeeded, but no user record was returned.');
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw AppAuthException(mapFirebaseAuthError(e.code), code: e.code);
    } catch (e) {
      throw AppAuthException('Unable to sign in right now. Please try again. ($e)');
    }
  }

  @override
  Future<AuthUser> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final fbUser = credential.user;
      if (fbUser == null) {
        throw const AppAuthException('Registration completed, but no user record was returned.');
      }
      if (displayName.trim().isNotEmpty) {
        await fbUser.updateDisplayName(displayName.trim());
      }
      return AuthUser(
        uid: fbUser.uid,
        email: fbUser.email ?? email.trim(),
        displayName: displayName.trim(),
      );
    } on FirebaseAuthException catch (e) {
      throw AppAuthException(mapFirebaseAuthError(e.code), code: e.code);
    } catch (e) {
      throw AppAuthException('Unable to create your account right now. ($e)');
    }
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  static AuthUser? _mapUser(User? user) {
    if (user == null) return null;
    return AuthUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
    );
  }

  /// Translates Firebase Auth error codes into clear, student-friendly messages.
  static String mapFirebaseAuthError(String code) {
    return switch (code) {
      'wrong-password' => 'Incorrect password. Please double-check and try again.',
      'invalid-credential' =>
        'Invalid email or password. Please verify your credentials and try again.',
      'invalid-email' => 'The email address format is invalid.',
      'user-not-found' => 'No account was found for that email address.',
      'email-already-in-use' =>
        'This email address is already registered. Please sign in instead.',
      'weak-password' =>
        'Your password is too weak. Please choose at least 6 characters.',
      'user-disabled' =>
        'This account has been disabled. Contact campus IT support.',
      'too-many-requests' =>
        'Too many consecutive attempts. Please wait a minute before trying again.',
      'network-request-failed' =>
        'Network connection unavailable. Check your internet and try again.',
      'operation-not-allowed' =>
        'Email/password authentication is not enabled in Firebase Console.',
      _ => 'Authentication failed ($code). Please try again.',
    };
  }
}

/// Local preview auth service used ONLY when Firebase has not been configured
/// yet (`DefaultFirebaseOptions.isConfigured == false`) and the user explicitly
/// chooses Local Preview Mode.
class PreviewAuthService implements AuthService {
  AuthUser? _currentUser;
  final _controller = StreamController<AuthUser?>.broadcast();

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Stream<AuthUser?> authStateChanges() => _controller.stream;

  @override
  Future<AuthUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final cleanEmail = email.trim();
    final namePart = cleanEmail.split('@').first.replaceAll('.', ' ');
    final formattedName = namePart
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
    _currentUser = AuthUser(
      uid: 'preview_${cleanEmail.hashCode.abs()}',
      email: cleanEmail,
      displayName: formattedName.isEmpty ? 'Campus Student' : formattedName,
    );
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<AuthUser> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final cleanEmail = email.trim();
    _currentUser = AuthUser(
      uid: 'preview_${cleanEmail.hashCode.abs()}',
      email: cleanEmail,
      displayName: displayName.trim(),
    );
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _controller.add(null);
  }
}
