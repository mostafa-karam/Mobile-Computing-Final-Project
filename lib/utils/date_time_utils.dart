import 'package:intl/intl.dart';

/// Weekday ordering, time parsing, and date/time formatting utilities.
class DateTimeUtils {
  DateTimeUtils._();

  /// Ordered academic week days starting from Saturday (common university week)
  /// through Friday, covering all 7 days of the week.
  static const List<String> weekdays = [
    'Saturday',
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
  ];

  /// Maps `DateTime.weekday` (1 = Monday .. 7 = Sunday) to display name.
  static String weekdayNameForDate(DateTime date) {
    return switch (date.weekday) {
      DateTime.monday => 'Monday',
      DateTime.tuesday => 'Tuesday',
      DateTime.wednesday => 'Wednesday',
      DateTime.thursday => 'Thursday',
      DateTime.friday => 'Friday',
      DateTime.saturday => 'Saturday',
      DateTime.sunday => 'Sunday',
      _ => 'Monday',
    };
  }

  static int weekdayOrderIndex(String day) {
    final idx = weekdays.indexWhere(
      (element) => element.toLowerCase() == day.trim().toLowerCase(),
    );
    return idx == -1 ? weekdays.length : idx;
  }

  /// Parses common time strings (e.g. `"09:00 AM"`, `"14:30"`, `"9:15 pm"`) into
  /// minutes since midnight for reliable chronological sorting.
  static int parseTimeToMinutes(String timeString) {
    final cleaned = timeString.trim().toUpperCase();
    final match = RegExp(
      r'^(\d{1,2}):(\d{2})(?:\s*(AM|PM))?$',
    ).firstMatch(cleaned);
    if (match == null) {
      // Fallback: extract first hour:minute occurrence if user entered a range like "09:00 AM - 10:30 AM"
      final rangeMatch = RegExp(
        r'(\d{1,2}):(\d{2})(?:\s*(AM|PM))?',
      ).firstMatch(cleaned);
      if (rangeMatch == null) return 24 * 60;
      return _convertToMinutes(
        int.parse(rangeMatch.group(1)!),
        int.parse(rangeMatch.group(2)!),
        rangeMatch.group(3),
      );
    }
    return _convertToMinutes(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      match.group(3),
    );
  }

  static int _convertToMinutes(int hour, int minute, String? period) {
    var h = hour;
    if (period == 'AM') {
      if (h == 12) h = 0;
    } else if (period == 'PM') {
      if (h != 12) h += 12;
    }
    return h.clamp(0, 23) * 60 + minute.clamp(0, 59);
  }

  static String formatAnnouncementTimestamp(DateTime timestamp, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final diff = reference.difference(timestamp);
    if (diff.inMinutes >= 0 && diff.inMinutes < 1) {
      return 'Just now • ${DateFormat('h:mm a').format(timestamp)}';
    }
    if (diff.inHours >= 0 && diff.inHours < 24 && timestamp.day == reference.day) {
      return 'Today, ${DateFormat('h:mm a').format(timestamp)}';
    }
    return DateFormat('EEE, MMM d, yyyy • h:mm a').format(timestamp);
  }

  static String formatShortDate(DateTime date) {
    return DateFormat('EEE, MMM d').format(date);
  }

  static String formatMemberSince(DateTime date) {
    return DateFormat('MMMM d, yyyy').format(date);
  }

  static String formatTimeOnly(DateTime date) {
    return DateFormat('h:mm a').format(date);
  }
}
