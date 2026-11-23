import 'package:easy_localization/easy_localization.dart';

import 'package:cources/src/features/auth/presentation/providers/auth_bloc.dart';
import 'package:cources/src/utils/failure.dart';

/// Maps typed transport failures to safe, localized auth copy.
///
/// Backend validation messages are shown only for 422 responses; transport
/// errors never leak Dio/URL/stack details into the UI.
String authFailureMessage(Failure failure, AuthOperation operation) {
  return switch (failure) {
    // Code-driven failures carry the backend's own actionable wording. These
    // also trigger a dedicated destination; see `handleApiFailure`.
    AccountSuspendedFailure(:final message) ||
    DeviceResetRequiredFailure(:final message) ||
    LevelNotAvailableFailure(:final message) ||
    LevelAccessDeniedFailure(:final message) ||
    ContentNotAvailableFailure(:final message) ||
    AssessmentNotAvailableFailure(:final message) =>
      message.trim().isEmpty ? 'auth.error_generic'.tr() : message.trim(),
    AccessExpiredFailure() => 'auth.error_generic'.tr(),
    NetworkFailure() => 'auth.error_network'.tr(),
    TimeoutFailure() => 'auth.error_timeout'.tr(),
    RateLimitFailure() => 'auth.error_rate_limit'.tr(),
    // The API sends an actionable reason on 403; show it rather than a
    // generic line.
    ForbiddenFailure(:final message) ||
    PasswordChangeRequiredFailure(:final message) =>
      message.trim().isEmpty ? 'auth.error_forbidden'.tr() : message.trim(),
    BadRequestFailure() ||
    NotFoundFailure() ||
    ConflictFailure() ||
    PayloadTooLargeFailure() ||
    UnsupportedMediaTypeFailure() =>
      'auth.error_generic'.tr(),
    // Login: the server explains why the credentials were rejected.
    UnauthorizedFailure(:final message)
        when operation == AuthOperation.login && message.trim().isNotEmpty =>
      message.trim(),
    UnauthorizedFailure() => _unauthorizedMessage(operation),
    ValidationFailure(:final message)
        when operation == AuthOperation.verifyEmail &&
            message.startsWith('Email is not verified yet') =>
      'auth.verification_pending'.tr(),
    ValidationFailure(:final message) =>
      message.trim().isEmpty ? 'auth.error_validation'.tr() : message.trim(),
    ServerFailure() => 'auth.error_server'.tr(),
    BackendUnavailableFailure() => 'auth.error_server'.tr(),
    FeatureNotSupportedFailure() => 'auth.error_generic'.tr(),
    RequestCancelledFailure() => 'auth.error_generic'.tr(),
    CacheFailure() => 'auth.error_generic'.tr(),
    UnknownFailure() => 'auth.error_generic'.tr(),
  };
}

String _unauthorizedMessage(AuthOperation operation) {
  return switch (operation) {
    AuthOperation.login => 'auth.invalid_credentials'.tr(),
    AuthOperation.verifyEmail => 'auth.error_unauthorized'.tr(),
    AuthOperation.resetPassword => 'auth.invalid_reset_token'.tr(),
    AuthOperation.changePassword => 'auth.current_password_incorrect'.tr(),
    AuthOperation.forgotPassword ||
    AuthOperation.resendVerification ||
    AuthOperation.updateProfile =>
      'auth.error_unauthorized'.tr(),
  };
}
