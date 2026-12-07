import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile.dart';

/// Contract for persisting and retrieving user profile documents in `users/{uid}`.
abstract class UserProfileService {
  Future<void> createUserProfile(UserProfile profile);
  Future<UserProfile?> getUserProfile(String uid);
  Stream<UserProfile?> watchUserProfile(String uid);
  Future<void> updateUserProfile({
    required String uid,
    required String name,
    required String photoUrl,
  });
}

/// Production Firestore implementation storing documents in the `users`
/// collection with document ID equal to the Firebase Auth UID.
class FirestoreUserProfileService implements UserProfileService {
  FirestoreUserProfileService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  @override
  Future<void> createUserProfile(UserProfile profile) async {
    await _usersCollection.doc(profile.uid).set(profile.toFirestoreMap());
  }

  @override
  Future<UserProfile?> getUserProfile(String uid) async {
    final snapshot = await _usersCollection.doc(uid).get();
    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }
    return UserProfile.fromMap(uid, snapshot.data()!);
  }

  @override
  Stream<UserProfile?> watchUserProfile(String uid) {
    return _usersCollection.doc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (!snapshot.exists || data == null) return null;
      return UserProfile.fromMap(uid, data);
    });
  }

  @override
  Future<void> updateUserProfile({
    required String uid,
    required String name,
    required String photoUrl,
  }) async {
    await _usersCollection.doc(uid).update({
      'name': name.trim(),
      'photoUrl': photoUrl.trim(),
    });
  }
}

/// In-memory preview implementation used only when Firebase is not configured.
class PreviewUserProfileService implements UserProfileService {
  final Map<String, UserProfile> _profiles = {};

  @override
  Future<void> createUserProfile(UserProfile profile) async {
    _profiles[profile.uid] = profile;
  }

  @override
  Future<UserProfile?> getUserProfile(String uid) async {
    return _profiles[uid];
  }

  @override
  Stream<UserProfile?> watchUserProfile(String uid) {
    return Stream.value(_profiles[uid]);
  }

  @override
  Future<void> updateUserProfile({
    required String uid,
    required String name,
    required String photoUrl,
  }) async {
    final existing = _profiles[uid];
    if (existing != null) {
      _profiles[uid] = existing.copyWith(
        name: name.trim(),
        photoUrl: photoUrl.trim(),
      );
    }
  }
}
