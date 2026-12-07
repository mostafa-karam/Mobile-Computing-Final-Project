import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/campus_config.dart';
import '../providers/announcements_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/schedule_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/weather_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/shell/main_shell_screen.dart';
import '../services/announcements_service.dart';
import '../services/auth_service.dart';
import '../services/preferences_service.dart';
import '../services/schedule_service.dart';
import '../services/user_profile_service.dart';
import '../services/weather_service.dart';
import 'router.dart';
import 'theme/app_theme.dart';

/// Root widget configuring global state providers, light/dark themes,
/// named routes, and authentication-aware navigation.
class SmartCampusApp extends StatelessWidget {
  const SmartCampusApp({
    super.key,
    required this.preferencesService,
    required this.scheduleService,
    required this.authService,
    required this.userProfileService,
    required this.announcementsService,
    required this.weatherService,
    required this.isFirebaseReady,
    this.initialThemeMode = ThemeMode.light,
  });

  final PreferencesService preferencesService;
  final ScheduleService scheduleService;
  final AuthService authService;
  final UserProfileService userProfileService;
  final AnnouncementsService announcementsService;
  final WeatherService weatherService;
  final bool isFirebaseReady;
  final ThemeMode initialThemeMode;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => ThemeProvider(
            preferencesService: preferencesService,
            initialThemeMode: initialThemeMode,
          ),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(
            authService: authService,
            userProfileService: userProfileService,
            isFirebaseReady: isFirebaseReady,
          ),
        ),
        ChangeNotifierProvider<ScheduleProvider>(
          create: (_) => ScheduleProvider(scheduleService: scheduleService)
            ..loadClasses(),
        ),
        ChangeNotifierProvider<AnnouncementsProvider>(
          create: (_) => AnnouncementsProvider(
            announcementsService: announcementsService,
          ),
        ),
        ChangeNotifierProvider<WeatherProvider>(
          create: (_) => WeatherProvider(weatherService: weatherService)
            ..fetchWeather(),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: CampusConfig.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: themeProvider.themeMode,
            onGenerateRoute: AppRoutes.onGenerateRoute,
            home: const _AuthGate(),
          );
        },
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.isInitializing) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (auth.isAuthenticated) {
      return const MainShellScreen();
    }
    return const LoginScreen();
  }
}
