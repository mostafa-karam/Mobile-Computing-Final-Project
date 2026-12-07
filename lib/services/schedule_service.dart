import 'package:hive_flutter/hive_flutter.dart';

import '../models/schedule_item.dart';
import '../utils/date_time_utils.dart';

/// 100% offline local persistence service for the student's class schedule,
/// backed exclusively by Hive. Has zero dependency on Firebase or the network.
class ScheduleService {
  static const String boxName = 'class_schedule_box';
  static int _idCounter = 0;

  Box<ScheduleItem>? _box;

  /// Initializes Hive and opens the schedule box. Safe to call repeatedly.
  Future<void> init({String? customDirectory}) async {
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ScheduleItemAdapter());
    }
    if (customDirectory != null) {
      Hive.init(customDirectory);
    } else {
      await Hive.initFlutter();
    }
    if (!Hive.isBoxOpen(boxName)) {
      _box = await Hive.openBox<ScheduleItem>(boxName);
    } else {
      _box = Hive.box<ScheduleItem>(boxName);
    }
  }

  /// Attaches an already opened Hive box (helpful in unit tests).
  void attachBox(Box<ScheduleItem> box) {
    _box = box;
  }

  Box<ScheduleItem> get _requireBox {
    final box = _box;
    if (box == null || !box.isOpen) {
      throw StateError('Schedule Hive box is not initialized.');
    }
    return box;
  }

  /// Returns all stored classes sorted by weekday order then start time.
  List<ScheduleItem> getAllClasses() {
    final items = _requireBox.values.toList();
    items.sort(compareScheduleItems);
    return items;
  }

  Future<ScheduleItem> addClass({
    required String courseName,
    required String day,
    required String time,
    required String room,
  }) async {
    _idCounter += 1;
    final id = 'cls_${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
    final item = ScheduleItem(
      id: id,
      courseName: courseName.trim(),
      day: day.trim(),
      time: time.trim(),
      room: room.trim(),
    );
    await _requireBox.put(id, item);
    return item;
  }

  Future<void> updateClass(ScheduleItem item) async {
    final cleaned = item.copyWith(
      courseName: item.courseName.trim(),
      day: item.day.trim(),
      time: item.time.trim(),
      room: item.room.trim(),
    );
    await _requireBox.put(cleaned.id, cleaned);
  }

  Future<void> deleteClass(String id) async {
    await _requireBox.delete(id);
  }

  Future<void> clearAll() async {
    await _requireBox.clear();
  }

  static int compareScheduleItems(ScheduleItem a, ScheduleItem b) {
    final dayCompare = DateTimeUtils.weekdayOrderIndex(a.day)
        .compareTo(DateTimeUtils.weekdayOrderIndex(b.day));
    if (dayCompare != 0) return dayCompare;

    final timeCompare = DateTimeUtils.parseTimeToMinutes(a.time)
        .compareTo(DateTimeUtils.parseTimeToMinutes(b.time));
    if (timeCompare != 0) return timeCompare;

    return a.courseName.toLowerCase().compareTo(b.courseName.toLowerCase());
  }
}
