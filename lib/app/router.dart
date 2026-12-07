import 'package:flutter/material.dart';

import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/schedule/schedule_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/shell/main_shell_screen.dart';

/// Named route table for clear screen transitions across the Smart Campus app.
class AppRoutes {
  AppRoutes._();

  static const String root = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String settings = '/settings';
  static const String offlineSchedule = '/offline-schedule';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    return switch (settings.name) {
      login => MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const LoginScreen(),
        ),
      register => MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const RegisterScreen(),
        ),
      home => MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const MainShellScreen(),
        ),
      AppRoutes.settings => MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SettingsScreen(),
        ),
      offlineSchedule => MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ScheduleScreen(standalone: true),
        ),
      _ => null,
    };
  }
}
