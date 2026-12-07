import 'package:flutter/material.dart';

import 'app/app.dart';
import 'services/announcements_service.dart';
import 'services/auth_service.dart';
import 'services/firebase_bootstrap.dart';
import 'services/preferences_service.dart';
import 'services/schedule_service.dart';
import 'services/user_profile_service.dart';
import 'services/weather_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize offline local persistence first so schedule and theme
  //    work immediately even in airplane mode.
  final preferencesService = PreferencesService();
  await preferencesService.init();
  final savedThemeMode = await preferencesService.loadThemeMode();

  final scheduleService = ScheduleService();
  await scheduleService.init();

  // 2. Initialize Firebase safely (falls back cleanly to unconfigured state
  //    until `flutterfire configure` is executed).
  final isFirebaseReady = await FirebaseBootstrap.initialize();

  final authService =
      isFirebaseReady ? FirebaseAuthService() : PreviewAuthService();
  final userProfileService = isFirebaseReady
      ? FirestoreUserProfileService()
      : PreviewUserProfileService();
  final announcementsService = isFirebaseReady
      ? RtdbAnnouncementsService()
      : PreviewAnnouncementsService();

  runApp(
    SmartCampusApp(
      preferencesService: preferencesService,
      scheduleService: scheduleService,
      authService: authService,
      userProfileService: userProfileService,
      announcementsService: announcementsService,
      weatherService: WeatherService(),
      isFirebaseReady: isFirebaseReady,
      initialThemeMode: savedThemeMode,
    ),
  );
}
