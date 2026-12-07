import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_campus/services/preferences_service.dart';
import 'package:smart_campus/services/schedule_service.dart';

class _OfflineHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    throw const SocketException('Network disabled (airplane mode simulation)');
  }
}

void main() {
  group('Offline ScheduleService (Hive persistence & CRUD)', () {
    late Directory tempDir;
    late ScheduleService service;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('smart_campus_hive_test_');
      service = ScheduleService();
      await service.init(customDirectory: tempDir.path);
    });

    tearDown(() async {
      await Hive.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('creates, reads, edits, deletes, and persists across box reopen', () async {
      // 1. Add two classes out of chronological order
      final afternoon = await service.addClass(
        courseName: 'Distributed Systems',
        day: 'Monday',
        time: '02:00 PM',
        room: 'Hall 301',
      );
      final morning = await service.addClass(
        courseName: 'Mobile Computing',
        day: 'Monday',
        time: '09:00 AM',
        room: 'Lab 102',
      );
      await service.addClass(
        courseName: 'Software Engineering',
        day: 'Saturday',
        time: '11:00 AM',
        room: 'Hall 101',
      );

      // Verify sorting: Saturday comes first in academic week, Monday 09:00 AM before 02:00 PM
      var all = service.getAllClasses();
      expect(all.length, 3);
      expect(all[0].courseName, 'Software Engineering');
      expect(all[1].id, morning.id);
      expect(all[2].id, afternoon.id);

      // 2. Simulate closing and reopening app in airplane mode
      await Hive.close();
      final reopenedService = ScheduleService();
      await reopenedService.init(customDirectory: tempDir.path);

      all = reopenedService.getAllClasses();
      expect(all.length, 3);

      // 3. Edit an existing class offline
      await reopenedService.updateClass(
        morning.copyWith(room: 'Smart Lab 5', time: '08:30 AM'),
      );
      final updatedMorning = reopenedService
          .getAllClasses()
          .firstWhere((item) => item.id == morning.id);
      expect(updatedMorning.room, 'Smart Lab 5');
      expect(updatedMorning.time, '08:30 AM');

      // 4. Delete a class offline
      await reopenedService.deleteClass(afternoon.id);
      expect(reopenedService.getAllClasses().length, 2);
      expect(
        reopenedService.getAllClasses().any((c) => c.id == afternoon.id),
        isFalse,
      );

      // 5. Reopen a second time to verify edits & deletions persisted
      await Hive.close();
      final finalService = ScheduleService();
      await finalService.init(customDirectory: tempDir.path);
      final persisted = finalService.getAllClasses();
      expect(persisted.length, 2);
      expect(
        persisted.firstWhere((c) => c.id == morning.id).room,
        'Smart Lab 5',
      );
    });

    test('operates 100% offline when all network HTTP connections are blocked',
        () async {
      await HttpOverrides.runZoned(
        () async {
          final created = await service.addClass(
            courseName: 'Operating Systems',
            day: 'Tuesday',
            time: '11:30 AM',
            room: 'Lab 3',
          );
          expect(service.getAllClasses().length, 1);

          await service.updateClass(created.copyWith(room: 'Hall 202'));
          expect(service.getAllClasses().first.room, 'Hall 202');

          await Hive.close();
          final offlineRestartService = ScheduleService();
          await offlineRestartService.init(customDirectory: tempDir.path);
          expect(offlineRestartService.getAllClasses().single.room, 'Hall 202');

          await offlineRestartService.deleteClass(created.id);
          expect(offlineRestartService.getAllClasses(), isEmpty);
        },
        createHttpClient: (_) =>
            _OfflineHttpOverrides().createHttpClient(null),
      );
    });
  });

  group('PreferencesService (SharedPreferences theme persistence)', () {
    test('saves and restores light, dark, and system ThemeMode', () async {
      SharedPreferences.setMockInitialValues({});
      final prefsService = PreferencesService();
      await prefsService.init();

      // Default is light
      expect(await prefsService.loadThemeMode(), ThemeMode.light);

      await prefsService.saveThemeMode(ThemeMode.dark);
      expect(await prefsService.loadThemeMode(), ThemeMode.dark);

      await prefsService.saveThemeMode(ThemeMode.system);
      expect(await prefsService.loadThemeMode(), ThemeMode.system);
    });
  });
}
