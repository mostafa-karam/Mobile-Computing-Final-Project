import 'package:flutter/material.dart';

import '../services/preferences_service.dart';

/// Manages the application [ThemeMode] and persists it via [PreferencesService].
class ThemeProvider extends ChangeNotifier {
  ThemeProvider({
    required this._preferencesService,
    ThemeMode initialThemeMode = ThemeMode.light,
  })  : _themeMode = initialThemeMode;

  final PreferencesService _preferencesService;
  ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;

  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _preferencesService.saveThemeMode(mode);
  }
}
