import 'package:flutter/foundation.dart';

import '../services/api/api_runtime.dart';
import 'app_config.dart';

/// Which backend features the Laravel API actually serves today.
///
/// Delivered (20 endpoints): auth (login / logout / initial-password / me),
/// the learning tree (`/v1/my-levels`, `/v1/levels/{id}`,
/// `/v1/levels/{id}/start`, `/v1/levels/{id}/progress`, `/v1/modules/{id}`,
/// `/v1/lectures/{id}`), lecture resources (`/v1/resources/{id}/download`),
/// lecture asks (`GET` and `POST /v1/lectures/{lecture}/asks`) and the full
/// assessment attempt lifecycle (`/v1/assessments/{id}`,
/// `/v1/assessments/{id}/attempts`, and the five `/v1/attempts/{id}` calls).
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
  /// inbox and the device-change request. Lecture asks are delivered and are
  /// not behind this flag.
  static bool get undeliveredVisible => _showUndelivered || !kReleaseMode;

  /// True when the app is talking to the real Laravel API.
  static bool get usingRealApi =>
      AppConfig.apiRuntime.mode == ApiRuntimeMode.real;

  /// The profile update endpoint is not delivered, so profile completion must
  /// never block the candidate in real mode.
  static bool get profileCompletionBlocks => !usingRealApi;

  /// Whether candidate verification state may gate content.
  ///
  /// `/v1/candidate/profile` and `/v1/candidate/entitlements` are not
  /// delivered, so `CandidateCubit` can never reach `approved` against the
  /// real API. Gating on it would lock every tab behind a 404. The account
  /// gate that actually works is `AuthGate`, which reads `GET /v1/me`.
  static bool get candidateStateBlocks => !usingRealApi;
}
