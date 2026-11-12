import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../utils/logger.dart';

/// Persists the app-wide light/dark choice on the current device.
class ThemePreferences {
  const ThemePreferences();

  static const themeKey = 'app.theme.v1';

  static const _lightValue = 'light';
  static const _darkValue = 'dark';

  Future<ThemeMode> load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return preferences.getString(themeKey) == _darkValue
          ? ThemeMode.dark
          : ThemeMode.light;
    } catch (error, stackTrace) {
      AppLogger.error(
        'Failed to load saved theme',
        error: error,
        stackTrace: stackTrace,
        category: LogCategory.app,
      );
      return ThemeMode.light;
    }
  }

  Future<void> save(ThemeMode mode) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        themeKey,
        mode == ThemeMode.dark ? _darkValue : _lightValue,
      );
    } catch (error, stackTrace) {
      AppLogger.error(
        'Failed to save theme',
        error: error,
        stackTrace: stackTrace,
        category: LogCategory.app,
      );
    }
  }
}
