import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/theme_preferences.dart';

/// Holds the app-wide light/dark preference. System mode is intentionally
/// unsupported so first launch and device appearance never change the theme.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({
    ThemeMode initialThemeMode = ThemeMode.light,
    ThemePreferences preferences = const ThemePreferences(),
  })  : _preferences = preferences,
        super(initialThemeMode == ThemeMode.system
            ? ThemeMode.light
            : initialThemeMode);

  final ThemePreferences _preferences;

  bool get isDark => state == ThemeMode.dark;

  Future<void> setDarkMode(bool enabled) async {
    final next = enabled ? ThemeMode.dark : ThemeMode.light;
    if (next == state) return;
    emit(next);
    await _preferences.save(next);
  }
}
