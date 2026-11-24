import 'package:cources/src/utils/utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists whether the user chose to browse the app without signing in.
///
/// Guest mode is a local choice only: it carries no token and grants no
/// server authorization, so protected content stays unavailable. It exists so
/// a visitor can reach the app shell without an email and password.
class GuestModePreferences {
  GuestModePreferences({Future<SharedPreferences> Function()? loader})
      : _load = loader ?? SharedPreferences.getInstance;

  static const String storageKey = 'auth.guest_mode.v1';

  final Future<SharedPreferences> Function() _load;

  Future<bool> isActive() async {
    try {
      final prefs = await _load();
      return prefs.getBool(storageKey) ?? false;
    } catch (error, stackTrace) {
      AppLogger.error(
        'Could not read guest mode state',
        error: error,
        stackTrace: stackTrace,
        category: LogCategory.app,
      );
      return false;
    }
  }

  Future<void> activate() async {
    try {
      final prefs = await _load();
      await prefs.setBool(storageKey, true);
    } catch (error, stackTrace) {
      AppLogger.error(
        'Could not persist guest mode',
        error: error,
        stackTrace: stackTrace,
        category: LogCategory.app,
      );
    }
  }

  Future<void> clear() async {
    try {
      final prefs = await _load();
      await prefs.remove(storageKey);
    } catch (error, stackTrace) {
      AppLogger.error(
        'Could not clear guest mode',
        error: error,
        stackTrace: stackTrace,
        category: LogCategory.app,
      );
    }
  }
}
