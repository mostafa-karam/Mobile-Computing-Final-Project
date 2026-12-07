import 'package:flutter/foundation.dart';

import '../models/schedule_item.dart';
import '../services/schedule_service.dart';
import '../utils/date_time_utils.dart';

/// Manages the offline-first student class schedule powered by Hive.
class ScheduleProvider extends ChangeNotifier {
  ScheduleProvider({required this._scheduleService});

  final ScheduleService _scheduleService;

  List<ScheduleItem> _classes = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ScheduleItem> get allClasses => List.unmodifiable(_classes);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String get todayWeekday => DateTimeUtils.weekdayNameForDate(DateTime.now());

  List<ScheduleItem> get todayClasses => classesForDay(todayWeekday);

  List<ScheduleItem> classesForDay(String day) {
    final normalized = day.trim().toLowerCase();
    return _classes
        .where((item) => item.day.trim().toLowerCase() == normalized)
        .toList();
  }

  Map<String, List<ScheduleItem>> get groupedByWeekday {
    final map = <String, List<ScheduleItem>>{};
    for (final day in DateTimeUtils.weekdays) {
      final list = classesForDay(day);
      if (list.isNotEmpty) {
        map[day] = list;
      }
    }
    return map;
  }

  void loadClasses() {
    _isLoading = true;
    _errorMessage = null;
    try {
      _classes = _scheduleService.getAllClasses();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to read offline schedule: $e';
      notifyListeners();
    }
  }

  Future<bool> addClass({
    required String courseName,
    required String day,
    required String time,
    required String room,
  }) async {
    _errorMessage = null;
    try {
      await _scheduleService.addClass(
        courseName: courseName,
        day: day,
        time: time,
        room: room,
      );
      _classes = _scheduleService.getAllClasses();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to save class: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateClass(ScheduleItem item) async {
    _errorMessage = null;
    try {
      await _scheduleService.updateClass(item);
      _classes = _scheduleService.getAllClasses();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update class: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteClass(String id) async {
    _errorMessage = null;
    try {
      await _scheduleService.deleteClass(id);
      _classes = _scheduleService.getAllClasses();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete class: $e';
      notifyListeners();
      return false;
    }
  }
}
