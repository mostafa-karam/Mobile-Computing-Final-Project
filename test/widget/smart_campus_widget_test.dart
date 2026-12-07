import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_campus/app/app.dart';
import 'package:smart_campus/models/schedule_item.dart';
import 'package:smart_campus/services/announcements_service.dart';
import 'package:smart_campus/services/auth_service.dart';
import 'package:smart_campus/services/preferences_service.dart';
import 'package:smart_campus/services/schedule_service.dart';
import 'package:smart_campus/services/user_profile_service.dart';
import 'package:smart_campus/services/weather_service.dart';
import 'package:smart_campus/widgets/campus_avatar.dart';

class _InMemoryScheduleService extends ScheduleService {
  final List<ScheduleItem> _items = [];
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
      id: 'mem_$_counter',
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
    final index = _items.indexWhere((e) => e.id == item.id);
    if (index != -1) {
      _items[index] = item;
    }
  }

  @override
  Future<void> deleteClass(String id) async {
    _items.removeWhere((e) => e.id == id);
  }
}

void main() {
  late _InMemoryScheduleService scheduleService;
  late PreferencesService preferencesService;

  MockClient buildWeatherMockClient() {
    return MockClient((_) async {
      return http.Response(
        jsonEncode({
          'current': {
            'time': '2026-12-07T11:00',
            'temperature_2m': 24.0,
            'relative_humidity_2m': 45,
            'apparent_temperature': 23.5,
            'is_day': 1,
            'precipitation': 0.0,
            'weather_code': 0,
            'wind_speed_10m': 9.5,
          },
          'daily': {
            'time': ['2026-12-07', '2026-12-08'],
            'weather_code': [0, 2],
            'temperature_2m_max': [25.0, 23.0],
            'temperature_2m_min': [14.0, 13.0],
          },
        }),
        200,
      );
    });
  }

  void configureMobileViewport(WidgetTester tester, {double textScale = 1.0}) {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferencesService = PreferencesService();
    await preferencesService.init();
    scheduleService = _InMemoryScheduleService();
  });

  Widget buildTestApp({bool isFirebaseReady = false}) {
    return SmartCampusApp(
      preferencesService: preferencesService,
      scheduleService: scheduleService,
      authService: PreviewAuthService(),
      userProfileService: PreviewUserProfileService(),
      announcementsService: PreviewAnnouncementsService(),
      weatherService: WeatherService(client: buildWeatherMockClient()),
      isFirebaseReady: isFirebaseReady,
      initialThemeMode: ThemeMode.light,
    );
  }

  testWidgets('CampusAvatar shows user initials when photoUrl is empty',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CampusAvatar(
            photoUrl: '',
            initials: 'MK',
          ),
        ),
      ),
    );

    expect(find.text('MK'), findsOneWidget);
  });

  testWidgets(
      'CampusAvatar falls back to user initials when network image fails to load',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CampusAvatar(
            photoUrl: 'https://invalid.example.invalid/broken-avatar.png',
            initials: 'MK',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('MK'), findsOneWidget);
  });

  testWidgets(
      'Login screen validates navigation to Registration and Offline Schedule',
      (tester) async {
    configureMobileViewport(tester);
    await tester.pumpWidget(buildTestApp(isFirebaseReady: true));
    await tester.pumpAndSettle();

    expect(find.text('Sign in to Smart Campus'), findsOneWidget);

    // Trigger form validation on empty Sign In submission
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your university email address.'), findsOneWidget);

    // Navigate to Registration screen
    final createAccountFinder = find.text('Create an account');
    await tester.ensureVisible(createAccountFinder);
    await tester.tap(createAccountFinder);
    await tester.pumpAndSettle();
    expect(find.text('Create Student Account'), findsOneWidget);

    // Navigate back to Login
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Offline Schedule directly from Login
    final offlineScheduleBtn = find.text('Open Offline Class Schedule (Hive)');
    await tester.ensureVisible(offlineScheduleBtn);
    await tester.tap(offlineScheduleBtn);
    await tester.pumpAndSettle();
    expect(find.text('Offline Class Schedule'), findsOneWidget);
  });

  testWidgets(
      'Full authenticated preview flow: navigation, offline schedule CRUD, profile edit, and dark mode persistence',
      (tester) async {
    configureMobileViewport(tester);
    await tester.pumpWidget(buildTestApp(isFirebaseReady: false));
    await tester.pumpAndSettle();

    // Enter Local Preview Mode
    await tester.tap(find.text('Explore App in Local Preview Mode'));
    await tester.pumpAndSettle();

    // Dashboard should show welcome message and live weather
    expect(find.text('Welcome back,'), findsOneWidget);
    final weatherFinder = find.textContaining('24°C • Clear Sky');
    await tester.scrollUntilVisible(
      weatherFinder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(weatherFinder, findsOneWidget);

    // Navigate to Schedule tab and add, edit, and delete a class offline
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Schedule'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add First Class'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Course Name'),
      'Mobile Computing',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Class Time'),
      '10:00 AM',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Room / Hall'),
      'Hall 305',
    );
    await tester.tap(find.text('Add to Schedule'));
    await tester.pumpAndSettle();

    expect(find.text('Mobile Computing'), findsOneWidget);
    expect(find.text('Room Hall 305'), findsOneWidget);

    // Edit the created class offline
    await tester.tap(find.byTooltip('Edit class').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Room / Hall'),
      'Lab 410',
    );
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(find.text('Room Lab 410'), findsOneWidget);

    // Delete the class offline
    await tester.tap(find.byTooltip('Delete class').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('No Classes Saved Yet'), findsOneWidget);

    // Navigate to Notices tab and verify announcements render
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Notices'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Midterm Exam Schedule Published'), findsOneWidget);

    // Navigate to Campus Info tab
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Campus'),
      ),
    );
    await tester.pumpAndSettle();
    final libraryFinder = find.text('Central University Library');
    await tester.scrollUntilVisible(
      libraryFinder,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(libraryFinder, findsOneWidget);

    // Navigate to Profile tab and edit name
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Profile'),
      ),
    );
    await tester.pumpAndSettle();
    final nameField = find.widgetWithText(TextFormField, 'Full Name');
    await tester.enterText(nameField, 'Mostafa Karam Updated');
    final saveBtn = find.text('Save Profile Changes');
    await tester.drag(find.byType(ListView).last, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();
    expect(find.text('Mostafa Karam Updated'), findsWidgets);

    // Open Settings and toggle Dark Mode (persisted in SharedPreferences)
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance & Theme'), findsOneWidget);

    await tester.tap(find.text('Dark Mode'));
    await tester.pumpAndSettle();

    expect(await preferencesService.loadThemeMode(), ThemeMode.dark);
    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);
  });

  testWidgets('Supports 2.0x device font scaling without overflow exceptions',
      (tester) async {
    configureMobileViewport(tester, textScale: 2.0);
    await tester.pumpWidget(buildTestApp(isFirebaseReady: false));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final previewBtn = find.text('Explore App in Local Preview Mode');
    await tester.ensureVisible(previewBtn);
    await tester.tap(previewBtn);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
