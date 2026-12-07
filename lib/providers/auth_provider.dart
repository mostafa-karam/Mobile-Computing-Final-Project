import 'dart:async';

import 'package:flutter/foundation.dart';

import '../config/campus_config.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/user_profile_service.dart';

/// Coordinates authentication state and the Firestore `users/{uid}` profile.
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required this._authService,
    required this._userProfileService,
    required this._isFirebaseReady,
  }) {
    _bootstrapAuthState();
  }

  final AuthService _authService;
  final UserProfileService _userProfileService;
  final bool _isFirebaseReady;

  StreamSubscription<AuthUser?>? _authSubscription;
  StreamSubscription<UserProfile?>? _profileSubscription;

  AuthUser? _authUser;
  UserProfile? _profile;
  bool _isInitializing = true;
  bool _isBusy = false;
  bool _isProfileLoading = false;
  bool _isPreviewMode = false;
  String? _errorMessage;
  String? _profileError;

  bool get isFirebaseReady => _isFirebaseReady;
  bool get isPreviewMode => _isPreviewMode;
  bool get isInitializing => _isInitializing;
  bool get isBusy => _isBusy;
  bool get isProfileLoading => _isProfileLoading;
  bool get isAuthenticated => _authUser != null;
  AuthUser? get authUser => _authUser;
  UserProfile? get profile => _profile;
  String? get errorMessage => _errorMessage;
  String? get profileError => _profileError;

  bool get isAdmin {
    final email = (_profile?.email ?? _authUser?.email ?? '').trim().toLowerCase();
    return CampusConfig.adminEmails.contains(email);
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  void _bootstrapAuthState() {
    _authUser = _authService.currentUser;
    if (_authUser != null) {
      _subscribeToProfile(_authUser!.uid);
    }
    _isInitializing = false;

    _authSubscription = _authService.authStateChanges().listen(
      (user) {
        _authUser = user;
        _isInitializing = false;
        if (user == null) {
          _profileSubscription?.cancel();
          _profileSubscription = null;
          _profile = null;
          _profileError = null;
        } else {
          _subscribeToProfile(user.uid);
        }
        notifyListeners();
      },
      onError: (Object error) {
        _isInitializing = false;
        _errorMessage = 'Authentication listener error: $error';
        notifyListeners();
      },
    );
  }

  void _subscribeToProfile(String uid) {
    _profileSubscription?.cancel();
    _isProfileLoading = true;
    _profileError = null;
    notifyListeners();

    _profileSubscription = _userProfileService.watchUserProfile(uid).listen(
      (loadedProfile) {
        _profile = loadedProfile ??
            UserProfile(
              uid: uid,
              name: _authUser?.displayName ?? '',
              email: _authUser?.email ?? '',
              photoUrl: '',
              createdAt: DateTime.now(),
            );
        _isProfileLoading = false;
        _profileError = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isProfileLoading = false;
        _profileError = 'Could not load profile from Firestore: $error';
        _profile ??= UserProfile(
          uid: uid,
          name: _authUser?.displayName ?? '',
          email: _authUser?.email ?? '',
          photoUrl: '',
          createdAt: DateTime.now(),
        );
        notifyListeners();
      },
    );
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      _authUser = user;
      await refreshProfile();
      _isBusy = false;
      notifyListeners();
      return true;
    } on AppAuthException catch (e) {
      _errorMessage = e.message;
      _isBusy = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Unexpected login error: $e';
      _isBusy = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String photoUrl = '',
  }) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authService.registerWithEmailAndPassword(
        email: email,
        password: password,
        displayName: name,
      );

      final newProfile = UserProfile(
        uid: user.uid,
        name: name.trim(),
        email: user.email,
        photoUrl: photoUrl.trim(),
        createdAt: DateTime.now(),
      );

      await _userProfileService.createUserProfile(newProfile);
      _authUser = user;
      _profile = newProfile;
      _isBusy = false;
      notifyListeners();
      return true;
    } on AppAuthException catch (e) {
      _errorMessage = e.message;
      _isBusy = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Account created, but failed to save profile: $e';
      _isBusy = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> refreshProfile() async {
    final user = _authUser;
    if (user == null) return;
    _isProfileLoading = true;
    _profileError = null;
    notifyListeners();
    try {
      final fetched = await _userProfileService.getUserProfile(user.uid);
      if (fetched != null) {
        _profile = fetched;
      } else {
        final fallback = UserProfile(
          uid: user.uid,
          name: user.displayName.isNotEmpty ? user.displayName : 'Campus Student',
          email: user.email,
          photoUrl: '',
          createdAt: DateTime.now(),
        );
        await _userProfileService.createUserProfile(fallback);
        _profile = fallback;
      }
      _isProfileLoading = false;
      notifyListeners();
    } catch (e) {
      _isProfileLoading = false;
      _profileError = 'Failed to fetch profile: $e';
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    required String name,
    required String photoUrl,
  }) async {
    final user = _authUser;
    if (user == null) return false;
    _isBusy = true;
    _profileError = null;
    notifyListeners();

    try {
      await _userProfileService.updateUserProfile(
        uid: user.uid,
        name: name,
        photoUrl: photoUrl,
      );
      _profile = (_profile ??
              UserProfile(
                uid: user.uid,
                name: name,
                email: user.email,
                photoUrl: photoUrl,
                createdAt: DateTime.now(),
              ))
          .copyWith(
        name: name.trim(),
        photoUrl: photoUrl.trim(),
      );
      _isBusy = false;
      notifyListeners();
      return true;
    } catch (e) {
      _profileError = 'Failed to update profile: $e';
      _isBusy = false;
      notifyListeners();
      return false;
    }
  }

  /// Allows exploring all UI screens in local preview mode ONLY when Firebase
  /// has not been configured yet.
  Future<void> enterPreviewMode({bool asAdmin = false}) async {
    _isPreviewMode = true;
    _errorMessage = null;
    final email = asAdmin ? CampusConfig.adminEmails.first : 'mostafa.karam@university.edu';
    final name = asAdmin ? 'Campus Admin' : 'Mostafa Karam';
    final user = await _authService.registerWithEmailAndPassword(
      email: email,
      password: 'PreviewUser123',
      displayName: name,
    );
    final previewProfile = UserProfile(
      uid: user.uid,
      name: name,
      email: email,
      photoUrl: '',
      createdAt: DateTime.now(),
    );
    await _userProfileService.createUserProfile(previewProfile);
    _authUser = user;
    _profile = previewProfile;
    notifyListeners();
  }

  Future<void> signOut() async {
    _isBusy = true;
    notifyListeners();
    try {
      await _authService.signOut();
      _isPreviewMode = false;
      _authUser = null;
      _profile = null;
      _errorMessage = null;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _profileSubscription?.cancel();
    super.dispose();
  }
}
