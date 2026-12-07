import 'dart:async';

import 'package:firebase_database/firebase_database.dart';

import '../models/announcement.dart';

/// Contract for streaming and managing campus announcements.
abstract class AnnouncementsService {
  Stream<List<Announcement>> watchAnnouncements();
  Future<void> createAnnouncement({
    required String title,
    required String body,
  });
  Future<void> updateAnnouncement(Announcement announcement);
  Future<void> deleteAnnouncement(String id);
}

/// Production Realtime Database implementation listening to `/announcements`.
///
/// Reflects added, edited, and deleted announcements in real time via
/// [DatabaseReference.onValue].
class RtdbAnnouncementsService implements AnnouncementsService {
  RtdbAnnouncementsService({FirebaseDatabase? database})
      : _database = database ?? FirebaseDatabase.instance;

  final FirebaseDatabase _database;

  DatabaseReference get _ref => _database.ref('announcements');

  @override
  Stream<List<Announcement>> watchAnnouncements() {
    return _ref.onValue.map((event) {
      final rawValue = event.snapshot.value;
      if (rawValue == null || rawValue is! Map) {
        return <Announcement>[];
      }
      final items = <Announcement>[];
      rawValue.forEach((key, value) {
        if (value is Map) {
          items.add(Announcement.fromMap(key.toString(), value));
        }
      });
      items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return items;
    });
  }

  @override
  Future<void> createAnnouncement({
    required String title,
    required String body,
  }) async {
    final newRef = _ref.push();
    final announcement = Announcement(
      id: newRef.key ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: title.trim(),
      body: body.trim(),
      timestamp: DateTime.now(),
    );
    await newRef.set(announcement.toMap());
  }

  @override
  Future<void> updateAnnouncement(Announcement announcement) async {
    await _ref.child(announcement.id).update(announcement.toMap());
  }

  @override
  Future<void> deleteAnnouncement(String id) async {
    await _ref.child(id).remove();
  }
}

/// In-memory preview announcement stream used ONLY when Firebase is not yet
/// configured so the UI can still be inspected and demonstrated locally.
class PreviewAnnouncementsService implements AnnouncementsService {
  PreviewAnnouncementsService() {
    final now = DateTime.now();
    _items = [
      Announcement(
        id: 'preview_1',
        title: 'Midterm Exam Schedule Published',
        body:
            'The Fall semester midterm timetable is now available. Verify your room assignments in the offline Class Schedule tab before exam week.',
        timestamp: now.subtract(const Duration(hours: 2)),
      ),
      Announcement(
        id: 'preview_2',
        title: 'Library Extended Study Hours',
        body:
            'Central University Library floors 2 and 3 will remain open until 10:00 PM Sunday through Thursday starting next week.',
        timestamp: now.subtract(const Duration(days: 1, hours: 3)),
      ),
      Announcement(
        id: 'preview_3',
        title: 'Annual Mobile Computing Demo Day',
        body:
            'Final project demonstrations take place in Engineering Hall B. Remember to test your offline schedule in airplane mode beforehand.',
        timestamp: now.subtract(const Duration(days: 3)),
      ),
    ];
    _controller.onListen = () => _emit();
  }

  late List<Announcement> _items;
  final _controller = StreamController<List<Announcement>>.broadcast();

  void _emit() {
    final sorted = List<Announcement>.from(_items)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    _controller.add(sorted);
  }

  @override
  Stream<List<Announcement>> watchAnnouncements() async* {
    yield List<Announcement>.from(_items)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    yield* _controller.stream;
  }

  @override
  Future<void> createAnnouncement({
    required String title,
    required String body,
  }) async {
    _items.add(
      Announcement(
        id: 'preview_${DateTime.now().millisecondsSinceEpoch}',
        title: title.trim(),
        body: body.trim(),
        timestamp: DateTime.now(),
      ),
    );
    _emit();
  }

  @override
  Future<void> updateAnnouncement(Announcement announcement) async {
    final index = _items.indexWhere((item) => item.id == announcement.id);
    if (index != -1) {
      _items[index] = announcement;
      _emit();
    }
  }

  @override
  Future<void> deleteAnnouncement(String id) async {
    _items.removeWhere((item) => item.id == id);
    _emit();
  }
}
