import 'package:cources/src/utils/utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists whether the user has completed or skipped onboarding.
class OnboardingPreferences {
  OnboardingPreferences({Future<SharedPreferences> Function()? loader})
      : _load = loader ?? SharedPreferences.getInstance;

  static const String storageKey = 'onboarding.completed.v1';

  final Future<SharedPreferences> Function() _load;

  Future<bool> isComplete() async {
    try {
      final prefs = await _load();
      return prefs.getBool(storageKey) ?? false;
    } catch (error, stackTrace) {
      AppLogger.error(
        'Could not read onboarding state',
        error: error,
        stackTrace: stackTrace,
        category: LogCategory.app,
      );
      return false;
    }
  }

  Future<void> complete() async {
    try {
      final prefs = await _load();
      await prefs.setBool(storageKey, true);
    } catch (error, stackTrace) {
      AppLogger.error(
        'Could not persist onboarding completion',
        error: error,
        stackTrace: stackTrace,
        category: LogCategory.app,
      );
    }
  }

  Future<void> reset() async {
    try {
      final prefs = await _load();
      await prefs.remove(storageKey);
    } catch (error, stackTrace) {
      AppLogger.error(
        'Could not reset onboarding state',
        error: error,
        stackTrace: stackTrace,
        category: LogCategory.app,
      );
    }
  }
}
