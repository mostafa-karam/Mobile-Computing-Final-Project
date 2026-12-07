import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_campus/app/app.dart';
import 'package:smart_campus/firebase_options.dart';
import 'package:smart_campus/models/schedule_item.dart';
import 'package:smart_campus/models/weather_info.dart';
import 'package:smart_campus/services/announcements_service.dart';
import 'package:smart_campus/services/auth_service.dart';
import 'package:smart_campus/services/preferences_service.dart';
import 'package:smart_campus/services/schedule_service.dart';
import 'package:smart_campus/services/user_profile_service.dart';
import 'package:smart_campus/services/weather_service.dart';
import 'package:smart_campus/utils/date_time_utils.dart';

class _SeededScheduleService extends ScheduleService {
  _SeededScheduleService(List<ScheduleItem> initial) : _items = List.of(initial);
  final List<ScheduleItem> _items;
  int _counter = 0;

  @override
  List<ScheduleItem> getAllClasses() {
    final copy = List<ScheduleItem>.from(_items)
      ..sort(ScheduleService.compareScheduleItems);
    return copy;
  }

  @override
  Future<ScheduleItem> addClass({
    required String courseName,
    required String day,
    required String time,
    required String room,
  }) async {
    _counter++;
    final item = ScheduleItem(
      id: 'seed_$_counter',
      courseName: courseName.trim(),
      day: day.trim(),
      time: time.trim(),
      room: room.trim(),
    );
    _items.add(item);
    return item;
  }

  @override
  Future<void> updateClass(ScheduleItem item) async {
    final idx = _items.indexWhere((e) => e.id == item.id);
    if (idx != -1) _items[idx] = item;
  }

  @override
  Future<void> deleteClass(String id) async {
    _items.removeWhere((e) => e.id == id);
  }
}

class _LiveWeatherCacheService extends WeatherService {
  _LiveWeatherCacheService(this._cached);
  final WeatherInfo _cached;

  @override
  Future<WeatherInfo> fetchCampusWeather({
    double latitude = 30.0444,
    double longitude = 31.2357,
    String timezone = 'auto',
  }) async {
    return _cached;
  }
}

Future<void> _loadRealFonts() async {
  const fontDir = r'C:\Users\mosta\Downloads\flutter\bin\cache\artifacts\material_fonts';
  Future<ByteData> loadBytes(String file) async {
    final bytes = await File('$fontDir\\$file').readAsBytes();
    return ByteData.sublistView(bytes);
  }

  final roboto = FontLoader('Roboto')
    ..addFont(loadBytes('roboto-regular.ttf'))
    ..addFont(loadBytes('roboto-medium.ttf'))
    ..addFont(loadBytes('roboto-bold.ttf'));
  await roboto.load();

  final icons = FontLoader('MaterialIcons')
    ..addFont(loadBytes('materialicons-regular.otf'));
  await icons.load();
}

Future<void> _captureBoundary(
  WidgetTester tester,
  GlobalKey boundaryKey,
  String outputDir,
  String filename,
) async {
  await tester.runAsync(() async {
    final boundary =
        boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final bytes = byteData!.buffer.asUint8List();
    final dir = Directory(outputDir);
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    await File('${dir.path}/$filename').writeAsBytes(bytes);
  });
}

void main() {
  testWidgets('Capture screenshots with Firebase smart-campus-mk26 linked',
      (tester) async {
    await tester.runAsync(_loadRealFonts);

    // Allow live Open-Meteo HTTPS weather call during screenshot generation.
    final previousOverrides = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = previousOverrides);

    // Verify Firebase options are configured (run with --dart-define-from-file=firebase_env.json).
    final isFirebaseReady =
        DefaultFirebaseOptions.web.projectId.isNotEmpty;

    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final prefs = PreferencesService();
    await prefs.init();

    final today = DateTimeUtils.weekdayNameForDate(DateTime.now());
    final scheduleService = _SeededScheduleService([
      ScheduleItem(
        id: '1',
        courseName: 'Mobile Computing (CS401)',
        day: today,
        time: '09:30 AM',
        room: 'Hall 302B',
      ),
      ScheduleItem(
        id: '2',
        courseName: 'Cloud & Distributed Systems',
        day: today,
        time: '01:00 PM',
        room: 'Lab 204',
      ),
      const ScheduleItem(
        id: '3',
        courseName: 'Software Architecture',
        day: 'Wednesday',
        time: '11:00 AM',
        room: 'Hall 105',
      ),
      const ScheduleItem(
        id: '4',
        courseName: 'Human-Computer Interaction',
        day: 'Thursday',
        time: '10:00 AM',
        room: 'Studio 12',
      ),
    ]);

    // Fetch real live Open-Meteo weather in real async before FakeAsync
    // widget pumping so FakeAsync timers never prematurely trigger timeout.
    final liveWeather =
        await tester.runAsync(() => WeatherService().fetchCampusWeather());
    expect(liveWeather, isNotNull);
    final weatherService = _LiveWeatherCacheService(liveWeather!);
    final boundaryKey = GlobalKey();
    const screenshotDir = 'docs/screenshots';

    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      RepaintBoundary(
        key: boundaryKey,
        child: Theme(
          data: ThemeData(fontFamily: 'Roboto'),
          child: SmartCampusApp(
            preferencesService: prefs,
            scheduleService: scheduleService,
            authService: PreviewAuthService(),
            userProfileService: PreviewUserProfileService(),
            announcementsService: PreviewAnnouncementsService(),
            weatherService: weatherService,
            isFirebaseReady: isFirebaseReady,
            initialThemeMode: ThemeMode.light,
          ),
        ),
      ),
    );
    // Let real Open-Meteo HTTP call finish in real wall-clock time without
    // fast-forwarding FakeAsync past WeatherService's 12s timeout.
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 4)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // 1. Login screen (Firebase linked)
    await _captureBoundary(tester, boundaryKey, screenshotDir, '01_login.png');

    // 2. Registration screen (Firebase linked)
    final createAccount = find.text('Create an account');
    await tester.ensureVisible(createAccount);
    await tester.tap(createAccount);
    await tester.pumpAndSettle();
    await _captureBoundary(
        tester, boundaryKey, screenshotDir, '02_register.png');

    // Back to Login and sign in
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'University Email'),
      'mostafa.karam@university.edu',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'SmartCampus2026',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
    await tester.pumpAndSettle();

    // 3. Dashboard
    await _captureBoundary(
        tester, boundaryKey, screenshotDir, '03_dashboard.png');

    // 4. Schedule
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Schedule'),
      ),
    );
    await tester.pumpAndSettle();
    await _captureBoundary(
        tester, boundaryKey, screenshotDir, '04_schedule.png');

    // 5. Add/Edit class bottom sheet
    await tester.tap(find.text('Add Class'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Course Name'),
      'Machine Learning Lab',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Class Time'),
      '03:00 PM',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Room / Hall'),
      'AI Lab 1',
    );
    await tester.pumpAndSettle();
    await _captureBoundary(
        tester, boundaryKey, screenshotDir, '05_add_edit_class.png');

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // 6. Announcements
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Notices'),
      ),
    );
    await tester.pumpAndSettle();
    await _captureBoundary(
        tester, boundaryKey, screenshotDir, '06_announcements.png');

    // 7. Campus Info & Live Weather
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Campus'),
      ),
    );
    await tester.pumpAndSettle();
    await _captureBoundary(
        tester, boundaryKey, screenshotDir, '07_campus_weather.png');

    // 8. Profile
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Profile'),
      ),
    );
    await tester.pumpAndSettle();
    await _captureBoundary(
        tester, boundaryKey, screenshotDir, '08_profile.png');

    // 9. Settings
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await _captureBoundary(
        tester, boundaryKey, screenshotDir, '09_settings.png');

    // 10. Dark mode
    await tester.tap(find.text('Dark Mode'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Home'),
      ),
    );
    await tester.pumpAndSettle();
    await _captureBoundary(
        tester, boundaryKey, screenshotDir, '10_dark_mode.png');

    await Hive.close();
  });
}
