import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a student or staff user profile stored in Firestore (`users/{uid}`).
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.photoUrl,
    required this.createdAt,
  });

  final String uid;
  final String name;
  final String email;
  final String photoUrl;
  final DateTime createdAt;

  /// Returns 1–2 uppercase initials derived from [name], or from [email] if
  /// [name] is blank.
  String get initials {
    final trimmed = name.trim();
    if (trimmed.isNotEmpty) {
      final parts = trimmed.split(RegExp(r'\s+'));
      if (parts.length >= 2) {
        return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
      }
      return parts.first[0].toUpperCase();
    }
    final emailTrimmed = email.trim();
    if (emailTrimmed.isNotEmpty) {
      return emailTrimmed[0].toUpperCase();
    }
    return '?';
  }

  /// Creates a [UserProfile] from a Firestore document map and document ID.
  factory UserProfile.fromMap(String uid, Map<String, dynamic> map) {
    return UserProfile(
      uid: uid,
      name: (map['name'] as String?)?.trim() ?? '',
      email: (map['email'] as String?)?.trim() ?? '',
      photoUrl: (map['photoUrl'] as String?)?.trim() ?? '',
      createdAt: _parseDateTime(map['createdAt']),
    );
  }

  /// Serializes the required Firestore fields (`name`, `email`, `photoUrl`, `createdAt`).
  Map<String, dynamic> toFirestoreMap() {
    return {
      'name': name.trim(),
      'email': email.trim(),
      'photoUrl': photoUrl.trim(),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Plain JSON-compatible map for testing and local serialization.
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name.trim(),
      'email': email.trim(),
      'photoUrl': photoUrl.trim(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  UserProfile copyWith({
    String? uid,
    String? name,
    String? email,
    String? photoUrl,
    DateTime? createdAt,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static DateTime _parseDateTime(dynamic raw) {
    if (raw is Timestamp) {
      return raw.toDate();
    }
    if (raw is DateTime) {
      return raw;
    }
    if (raw is int) {
      return DateTime.fromMillisecondsSinceEpoch(raw);
    }
    if (raw is String) {
      return DateTime.tryParse(raw) ?? DateTime.now();
    }
    return DateTime.now();
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserProfile &&
        other.uid == uid &&
        other.name == name &&
        other.email == email &&
        other.photoUrl == photoUrl &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(uid, name, email, photoUrl, createdAt);
}
