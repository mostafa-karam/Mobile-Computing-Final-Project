import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/announcement.dart';
import '../services/announcements_service.dart';

/// Streams live campus announcements from Firebase Realtime Database.
class AnnouncementsProvider extends ChangeNotifier {
  AnnouncementsProvider({required this._announcementsService}) {
    subscribe();
  }

  final AnnouncementsService _announcementsService;

  StreamSubscription<List<Announcement>>? _subscription;
  List<Announcement> _announcements = [];
  bool _isLoading = true;
  bool _isMutating = false;
  String? _errorMessage;

  List<Announcement> get announcements => List.unmodifiable(_announcements);
  bool get isLoading => _isLoading;
  bool get isMutating => _isMutating;
  String? get errorMessage => _errorMessage;

  void subscribe() {
    _subscription?.cancel();
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _subscription = _announcementsService.watchAnnouncements().listen(
      (items) {
        _announcements = items;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _errorMessage = 'Unable to sync announcements: $error';
        notifyListeners();
      },
    );
  }

  Future<bool> createAnnouncement({
    required String title,
    required String body,
  }) async {
    _isMutating = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _announcementsService.createAnnouncement(title: title, body: body);
      _isMutating = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isMutating = false;
      _errorMessage = 'Could not publish announcement: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateAnnouncement(Announcement announcement) async {
    _isMutating = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _announcementsService.updateAnnouncement(announcement);
      _isMutating = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isMutating = false;
      _errorMessage = 'Could not update announcement: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteAnnouncement(String id) async {
    _isMutating = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _announcementsService.deleteAnnouncement(id);
      _isMutating = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isMutating = false;
      _errorMessage = 'Could not delete announcement: $e';
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
