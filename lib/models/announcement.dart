/// Represents a live campus announcement stored in Firebase Realtime Database.
class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
  });

  final String id;
  final String title;
  final String body;
  final DateTime timestamp;

  /// Parses an announcement entry from Firebase Realtime Database.
  factory Announcement.fromMap(String id, Map<dynamic, dynamic> map) {
    return Announcement(
      id: id,
      title: (map['title']?.toString() ?? '').trim(),
      body: (map['body']?.toString() ?? '').trim(),
      timestamp: _parseTimestamp(map['timestamp']),
    );
  }

  /// Serializes to the required Realtime Database schema (`title`, `body`, `timestamp`).
  Map<String, dynamic> toMap() {
    return {
      'title': title.trim(),
      'body': body.trim(),
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }

  Announcement copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? timestamp,
  }) {
    return Announcement(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  static DateTime _parseTimestamp(dynamic raw) {
    if (raw is int) {
      // Handle both millisecond and second epoch integers safely.
      if (raw < 1000000000000) {
        return DateTime.fromMillisecondsSinceEpoch(raw * 1000);
      }
      return DateTime.fromMillisecondsSinceEpoch(raw);
    }
    if (raw is double) {
      return DateTime.fromMillisecondsSinceEpoch(raw.toInt());
    }
    if (raw is String) {
      final asInt = int.tryParse(raw);
      if (asInt != null) {
        return _parseTimestamp(asInt);
      }
      return DateTime.tryParse(raw) ?? DateTime.now();
    }
    return DateTime.now();
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Announcement &&
        other.id == id &&
        other.title == title &&
        other.body == body &&
        other.timestamp == timestamp;
  }

  @override
  int get hashCode => Object.hash(id, title, body, timestamp);
}
