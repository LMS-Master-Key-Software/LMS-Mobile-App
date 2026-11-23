import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';

import 'api_error_mapper.dart';

/// Domain-level failure hierarchy. Prefer exhaustive `switch` over `is` checks.
sealed class Failure extends Equatable {
  const Failure(this.message, {this.error, this.requestId});

  final String message;
  final Object? error;
  final String? requestId;

  /// Machine code from the API error envelope, when available.
  ///
  /// Example: `REVIEW_NOT_AVAILABLE` on a 409 assessment review response.
  String? get code {
    final failureError = error;
    return failureError is DioException
        ? ApiErrorMapper.responseCode(failureError.response?.data)
        : null;
  }

  /// Maps thrown objects into a typed [Failure] for railway-style APIs.
  ///
  /// Delegates to [ApiErrorMapper], the single mapping authority.
  factory Failure.fromException(Object error, [StackTrace? stackTrace]) =>
      ApiErrorMapper.fromException(error, stackTrace);

  @override
  List<Object?> get props => [message, error, requestId];

  @override
  String toString() => message;
}

final class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.error, super.requestId});
}

final class ValidationFailure extends Failure {
  const ValidationFailure(
    super.message, {
    super.error,
    super.requestId,
    this.fieldErrors = const {},
  });

  /// Per-field messages from a 422 response, keyed by the request field name.
  ///
  /// The Laravel API returns the bag under `error` (not Laravel's default
  /// `errors`), so both spellings are accepted.
  final Map<String, List<String>> fieldErrors;

  /// First message for [field], when the server rejected it.
  String? errorFor(String field) {
    final messages = fieldErrors[field];
    return (messages == null || messages.isEmpty) ? null : messages.first;
  }

  @override
  List<Object?> get props => [...super.props, fieldErrors];
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure(super.message, {super.error, super.requestId});
}

final class ForbiddenFailure extends Failure {
  const ForbiddenFailure(super.message, {super.error, super.requestId});
}

/// The account must replace its initial password before other endpoints work.
final class PasswordChangeRequiredFailure extends Failure {
  const PasswordChangeRequiredFailure(super.message,
      {super.error, super.requestId});
}

final class BadRequestFailure extends Failure {
  const BadRequestFailure(super.message, {super.error, super.requestId});
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message, {super.error, super.requestId});
}

final class ConflictFailure extends Failure {
  const ConflictFailure(super.message, {super.error, super.requestId});
}

final class PayloadTooLargeFailure extends Failure {
  const PayloadTooLargeFailure(super.message, {super.error, super.requestId});
}

final class UnsupportedMediaTypeFailure extends Failure {
  const UnsupportedMediaTypeFailure(super.message,
      {super.error, super.requestId});
}

final class RateLimitFailure extends Failure {
  const RateLimitFailure(super.message, {super.error, super.requestId});
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure(super.message, {super.error, super.requestId});
}

final class CacheFailure extends Failure {
  const CacheFailure(super.message, {super.error, super.requestId});
}

final class NetworkFailure extends Failure {
  const NetworkFailure(super.message, {super.error, super.requestId});
}

final class BackendUnavailableFailure extends Failure {
  const BackendUnavailableFailure(super.message,
      {super.error, super.requestId});
}

final class FeatureNotSupportedFailure extends Failure {
  const FeatureNotSupportedFailure(super.message,
      {super.error, super.requestId});
}

final class RequestCancelledFailure extends Failure {
  const RequestCancelledFailure(super.message, {super.error, super.requestId});
}

final class UnknownFailure extends Failure {
  const UnknownFailure(super.message, {super.error, super.requestId});
}

final class AccessExpiredFailure extends Failure {
  const AccessExpiredFailure(super.message, {super.error, super.requestId});
}

// ───────────────────── Code-driven failures (ApiErrorCode) ────────────────────
//
// Each of these carries a dedicated destination or full-screen presentation.
// They exist so the UI can react to the backend's machine code instead of
// flattening every 4xx into one generic message.

/// 403 `ACCOUNT_SUSPENDED` — the account was suspended by an administrator.
///
/// The local token must be cleared; the candidate cannot continue.
final class AccountSuspendedFailure extends Failure {
  const AccountSuspendedFailure(super.message, {super.error, super.requestId});
}

/// 409 `DEVICE_RESET_REQUIRED` — the account is bound to another installation.
final class DeviceResetRequiredFailure extends Failure {
  const DeviceResetRequiredFailure(super.message,
      {super.error, super.requestId});
}

/// 409 `LEVEL_NOT_AVAILABLE` — the level has no published release to pin.
final class LevelNotAvailableFailure extends Failure {
  const LevelNotAvailableFailure(super.message, {super.error, super.requestId});
}

/// 403 `LEVEL_ACCESS_DENIED` — the candidate is not entitled to this level.
final class LevelAccessDeniedFailure extends Failure {
  const LevelAccessDeniedFailure(super.message, {super.error, super.requestId});
}

/// 404 `CONTENT_NOT_AVAILABLE` — the content is not in the pinned release.
final class ContentNotAvailableFailure extends Failure {
  const ContentNotAvailableFailure(super.message,
      {super.error, super.requestId});
}

/// 404 `ASSESSMENT_NOT_AVAILABLE` — no assessment published for the release.
final class AssessmentNotAvailableFailure extends Failure {
  const AssessmentNotAvailableFailure(super.message,
      {super.error, super.requestId});
}
