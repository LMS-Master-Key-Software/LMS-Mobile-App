import 'package:flutter/foundation.dart';

import '../services/api/api_runtime.dart';
import 'app_config.dart';

/// Which backend features the Laravel API actually serves today.
///
/// Delivered: auth (login / logout / initial-password / me), the learning tree
/// (`/v1/my-levels`, `/v1/levels/{id}`, `/v1/modules/{id}`,
/// `/v1/lectures/{id}`) and lecture resources
/// (`/v1/resources/{id}/download`).
///
/// Everything else still runs on fixtures. Those entry points stay available
/// in debug so the screens can be reviewed, and are hidden in release so mock
/// content can never reach a candidate.
abstract final class DeliveredFeatures {
  /// Escape hatch for a release build that should still show the mock-backed
  /// screens (internal demo). Off by default.
  static const _showUndelivered =
      bool.fromEnvironment('SHOW_UNDELIVERED_FEATURES', defaultValue: false);

  /// Single flag guarding every not-yet-delivered feature.
  ///
  /// Features behind it: profile update, lecture/module/course comments,
  /// module discussions, quizzes and exams, certificates, the notification
  /// inbox and the device-change request.
  static bool get undeliveredVisible => _showUndelivered || !kReleaseMode;

  /// True when the app is talking to the real Laravel API.
  static bool get usingRealApi =>
      AppConfig.apiRuntime.mode == ApiRuntimeMode.real;

  /// The profile update endpoint is not delivered, so profile completion must
  /// never block the candidate in real mode.
  static bool get profileCompletionBlocks => !usingRealApi;
}
