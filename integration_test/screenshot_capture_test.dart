import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_campus/app/app.dart';
import 'package:smart_campus/services/announcements_service.dart';
import 'package:smart_campus/services/auth_service.dart';
import 'package:smart_campus/services/firebase_bootstrap.dart';
import 'package:smart_campus/services/preferences_service.dart';
import 'package:smart_campus/services/schedule_service.dart';
import 'package:smart_campus/services/user_profile_service.dart';
import 'package:smart_campus/services/weather_service.dart';
import 'package:smart_campus/utils/date_time_utils.dart';

Future<void> _captureBoundary(
  GlobalKey boundaryKey,
  String outputDir,
  String filename,
) async {
  final boundary =
      boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: 2.0);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  final bytes = byteData!.buffer.asUint8List();
  final dir = Directory(outputDir);
  if (!dir.existsSync()) {
    dir.createSync(recursive: true);
  }
  final file = File('${dir.path}/$filename');
  await file.writeAsBytes(bytes);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const screenshotDir = String.fromEnvironment(
    'SCREENSHOT_DIR',
    defaultValue: 'docs/screenshots',
  );

  testWidgets('Capture live screenshots of all Smart Campus screens',
      (tester) async {
    final isFirebaseReady = await FirebaseBootstrap.initialize();
    expect(isFirebaseReady, isTrue);

    final tempDir = await Directory.systemTemp.createTemp('sc_screenshots_');
    SharedPreferences.setMockInitialValues({});
    final prefs = PreferencesService();
    await prefs.init();

    final scheduleService = ScheduleService();
    await scheduleService.init(customDirectory: tempDir.path);

    // Pre-populate realistic university classes including today's weekday
    final today = DateTimeUtils.weekdayNameForDate(DateTime.now());
    await scheduleService.addClass(
      courseName: 'Mobile Computing (CS401)',
      day: today,
      time: '09:30 AM',
      room: 'Hall 302B',
    );
    await scheduleService.addClass(
      courseName: 'Cloud & Distributed Systems',
      day: today,
      time: '01:00 PM',
      room: 'Lab 204',
    );
    await scheduleService.addClass(
      courseName: 'Software Architecture',
      day: 'Wednesday',
      time: '11:00 AM',
      room: 'Hall 105',
    );
    await scheduleService.addClass(
      courseName: 'Human-Computer Interaction',
      day: 'Thursday',
      time: '10:00 AM',
      room: 'Studio 12',
    );

    final boundaryKey = GlobalKey();
    final app = SmartCampusApp(
      preferencesService: prefs,
      scheduleService: scheduleService,
      authService: PreviewAuthService(),
      userProfileService: PreviewUserProfileService(),
      announcementsService: PreviewAnnouncementsService(),
      weatherService: WeatherService(),
      isFirebaseReady: isFirebaseReady,
      initialThemeMode: ThemeMode.light,
    );

    await tester.pumpWidget(
      Material(
        color: Colors.black,
        child: Center(
          child: RepaintBoundary(
            key: boundaryKey,
            child: SizedBox(
              width: 412,
              height: 915,
              child: MediaQuery(
                data: const MediaQueryData(size: Size(412, 915)),
                child: app,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // 1. Login screen (Firebase linked)
    await _captureBoundary(boundaryKey, screenshotDir, '01_login.png');

    // 2. Registration screen (Firebase linked)
    final createAccount = find.text('Create an account');
    await tester.ensureVisible(createAccount);
    await tester.tap(createAccount);
    await tester.pumpAndSettle();
    await _captureBoundary(boundaryKey, screenshotDir, '02_register.png');

    // Return to Login and sign in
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
    // Allow live Open-Meteo HTTPS request to complete
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // 3. Dashboard screen
    await _captureBoundary(boundaryKey, screenshotDir, '03_dashboard.png');

    // 4. Schedule screen
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Schedule'),
      ),
    );
    await tester.pumpAndSettle();
    await _captureBoundary(boundaryKey, screenshotDir, '04_schedule.png');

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
    await _captureBoundary(boundaryKey, screenshotDir, '05_add_edit_class.png');

    // Close bottom sheet
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // 6. Announcements screen
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Notices'),
      ),
    );
    await tester.pumpAndSettle();
    await _captureBoundary(boundaryKey, screenshotDir, '06_announcements.png');

    // 7. Campus Info & Live Weather screen
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Campus'),
      ),
    );
    await tester.pumpAndSettle();
    await _captureBoundary(boundaryKey, screenshotDir, '07_campus_weather.png');

    // 8. Profile screen
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Profile'),
      ),
    );
    await tester.pumpAndSettle();
    await _captureBoundary(boundaryKey, screenshotDir, '08_profile.png');

    // 9. Settings screen (Light mode)
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await _captureBoundary(boundaryKey, screenshotDir, '09_settings.png');

    // 10. Dark mode (toggle in Settings, navigate back to Dashboard to showcase dark theme)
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
    await _captureBoundary(boundaryKey, screenshotDir, '10_dark_mode.png');

    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });
}
