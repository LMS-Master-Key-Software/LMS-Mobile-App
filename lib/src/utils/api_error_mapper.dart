import 'package:dio/dio.dart';

import 'error_handler.dart';
import 'failure.dart';

/// Machine codes carried by the API error envelope under `error.code`.
///
/// The backend sends an actionable code with most 4xx responses. The app must
/// react to the code, not to the bare status, so the candidate sees the
/// specific instruction instead of a generic "something went wrong".
abstract final class ApiErrorCode {
  /// The account was suspended by an administrator.
  static const String accountSuspended = 'ACCOUNT_SUSPENDED';

  /// The account is bound to a different installation.
  static const String deviceResetRequired = 'DEVICE_RESET_REQUIRED';

  /// The admin-issued password must be replaced before anything else works.
  static const String passwordChangeRequired = 'PASSWORD_CHANGE_REQUIRED';

  /// The level has no published release to pin an attempt against.
  static const String levelNotAvailable = 'LEVEL_NOT_AVAILABLE';

  /// The candidate is not entitled to this level.
  static const String levelAccessDenied = 'LEVEL_ACCESS_DENIED';

  /// The requested content is not part of the pinned release.
  static const String contentNotAvailable = 'CONTENT_NOT_AVAILABLE';

  /// The assessment is not published for the pinned release.
  static const String assessmentNotAvailable = 'ASSESSMENT_NOT_AVAILABLE';

  /// The bearer token is missing, expired or rejected.
  static const String unauthenticated = 'UNAUTHENTICATED';

  /// A signed playback URL expired and must be re-requested.
  static const String playbackAuthorizationExpired =
      'PLAYBACK_AUTHORIZATION_EXPIRED';

  /// The assessment policy forbids opening the answer review.
  static const String reviewNotAvailable = 'REVIEW_NOT_AVAILABLE';

  /// Every code this app reacts to by name.
  static const Set<String> all = {
    accountSuspended,
    deviceResetRequired,
    passwordChangeRequired,
    levelNotAvailable,
    levelAccessDenied,
    contentNotAvailable,
    assessmentNotAvailable,
    unauthenticated,
    playbackAuthorizationExpired,
    reviewNotAvailable,
  };
}

/// The one place where a transport error becomes a typed [Failure].
///
/// [Failure.fromException] delegates here, so every call site — Dio requests,
/// mock fixtures, rethrown parse errors — produces the same typed result.
///
/// Precedence is deliberate: a recognised `error.code` wins over the HTTP
/// status. A backend that sends `ACCOUNT_SUSPENDED` with the "wrong" status
/// still reaches the suspended screen rather than a generic error toast.
abstract final class ApiErrorMapper {
  /// Maps any thrown object. Non-Dio errors degrade to network/unknown.
  static Failure fromException(Object error, [StackTrace? stackTrace]) {
    if (error is Failure) return error;
    if (error is DioException) return fromDio(error);

    final message = AppErrorHandler.format(error);
    final text = error.toString();
    if (text.contains('SocketException') || text.contains('Network')) {
      return NetworkFailure(
        'Unable to reach the server. Check your connection and try again.',
        error: error,
      );
    }
    return UnknownFailure(message, error: error);
  }

  /// Maps a Dio error, reading the status, the error envelope and the 422 bag.
  static Failure fromDio(DioException error) {
    if (error.error is Failure) return error.error! as Failure;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return TimeoutFailure(
          'The request timed out. Check your connection and try again.',
          error: error,
        );
      case DioExceptionType.connectionError:
      case DioExceptionType.badCertificate:
        return NetworkFailure(
          'Unable to reach the server. Check your connection and try again.',
          error: error,
        );
      case DioExceptionType.cancel:
        return RequestCancelledFailure(
          'The request was cancelled.',
          error: error,
        );
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        break;
    }

    final status = error.response?.statusCode;
    if (status == null) {
      return NetworkFailure(
        'Unable to reach the server. Check your connection and try again.',
        error: error,
      );
    }

    return fromResponse(
      status: status,
      code: responseCode(error.response?.data),
      message: responseMessage(error.response?.data),
      fieldErrors: fieldErrors(error.response?.data),
      requestId: requestId(error),
      error: error,
    );
  }

  /// Pure mapping of one parsed error envelope. Unit-testable without Dio.
  static Failure fromResponse({
    required int status,
    String? code,
    String? message,
    Map<String, List<String>> fieldErrors = const {},
    String? requestId,
    Object? error,
  }) {
    final normalizedCode = code?.trim().toUpperCase();
    final serverMessage = message?.trim();
    String text(String fallback) =>
        serverMessage == null || serverMessage.isEmpty
            ? fallback
            : serverMessage;

    // The code is authoritative when the app knows it by name.
    switch (normalizedCode) {
      case ApiErrorCode.accountSuspended:
        return AccountSuspendedFailure(
          text('Your account has been suspended. Contact support for help.'),
          error: error,
          requestId: requestId,
        );
      case ApiErrorCode.deviceResetRequired:
        return DeviceResetRequiredFailure(
          text('This account is already active on another device.'),
          error: error,
          requestId: requestId,
        );
      case ApiErrorCode.passwordChangeRequired:
        return PasswordChangeRequiredFailure(
          text('Change the initial password to continue.'),
          error: error,
          requestId: requestId,
        );
      case ApiErrorCode.levelNotAvailable:
        return LevelNotAvailableFailure(
          text('This level has no published release.'),
          error: error,
          requestId: requestId,
        );
      case ApiErrorCode.levelAccessDenied:
        return LevelAccessDeniedFailure(
          text('Level access is denied.'),
          error: error,
          requestId: requestId,
        );
      case ApiErrorCode.contentNotAvailable:
        return ContentNotAvailableFailure(
          text('Content is unavailable.'),
          error: error,
          requestId: requestId,
        );
      case ApiErrorCode.assessmentNotAvailable:
        return AssessmentNotAvailableFailure(
          text('Assessment is not available.'),
          error: error,
          requestId: requestId,
        );
      case ApiErrorCode.unauthenticated:
        return UnauthorizedFailure(
          text('Your session has ended. Sign in again to continue.'),
          error: error,
          requestId: requestId,
        );
      case ApiErrorCode.playbackAuthorizationExpired:
        return AccessExpiredFailure(
          text('Playback authorization expired.'),
          error: error,
          requestId: requestId,
        );
    }

    if (status == 410) {
      return AccessExpiredFailure(
        text('Playback authorization expired.'),
        error: error,
        requestId: requestId,
      );
    }

    final fallback = text(statusMessage(status));
    return switch (status) {
      400 => BadRequestFailure(fallback, error: error, requestId: requestId),
      401 => UnauthorizedFailure(fallback, error: error, requestId: requestId),
      403 => ForbiddenFailure(fallback, error: error, requestId: requestId),
      404 => NotFoundFailure(fallback, error: error, requestId: requestId),
      409 => ConflictFailure(fallback, error: error, requestId: requestId),
      413 =>
        PayloadTooLargeFailure(fallback, error: error, requestId: requestId),
      415 => UnsupportedMediaTypeFailure(fallback,
          error: error, requestId: requestId),
      422 => ValidationFailure(
          fallback,
          error: error,
          requestId: requestId,
          fieldErrors: fieldErrors,
        ),
      429 => RateLimitFailure(fallback, error: error, requestId: requestId),
      >= 500 => ServerFailure(fallback, error: error, requestId: requestId),
      _ => UnknownFailure(fallback, error: error, requestId: requestId),
    };
  }

  /// Reads `code` from the error envelope, at the root or under `error`.
  static String? responseCode(Object? data) {
    if (data is! Map) return null;
    if (data['code'] is String) return data['code'] as String;
    final body = data['error'];
    if (body is Map && body['code'] is String) return body['code'] as String;
    return null;
  }

  /// Reads the human message, falling back to the first validation detail.
  static String? responseMessage(Object? data) {
    if (data is String) return cleanMessage(data);
    if (data is! Map) return null;

    for (final key in const ['message', 'error']) {
      final message = cleanMessage(data[key]);
      if (message != null) return message;
    }

    final errors = data['errors'];
    if (errors is Map) {
      for (final value in errors.values) {
        final message = cleanMessage(value);
        if (message != null) return message;
        if (value is Iterable) {
          for (final item in value) {
            final nested = cleanMessage(item);
            if (nested != null) return nested;
          }
        }
      }
    }
    return null;
  }

  /// Reads a 422 field bag. Laravel's default key is `errors`; this API uses
  /// `error`. A map whose values are not message lists (for example
  /// `{"code": "..."}`) is a machine code, not a field bag.
  static Map<String, List<String>> fieldErrors(Object? data) {
    if (data is! Map) return const {};
    for (final key in const ['error', 'errors']) {
      final bag = data[key];
      if (bag is! Map) continue;
      final parsed = <String, List<String>>{};
      for (final entry in bag.entries) {
        final value = entry.value;
        if (value is String) {
          final message = cleanMessage(value);
          if (message != null) parsed['${entry.key}'] = [message];
        } else if (value is Iterable) {
          final messages =
              value.whereType<String>().map(cleanMessage).nonNulls.toList();
          if (messages.isNotEmpty) parsed['${entry.key}'] = messages;
        }
      }
      if (parsed.length == 1 && parsed.containsKey('code')) continue;
      if (parsed.isNotEmpty) return parsed;
    }
    return const {};
  }

  /// Correlation id from the `x-request-id` header or the body.
  static String? requestId(DioException error) {
    final header = error.response?.headers.value('x-request-id');
    final data = error.response?.data;
    final bodyValue = data is Map ? data['request_id'] : null;
    final value = header ?? (bodyValue is String ? bodyValue : null);
    if (value == null || !RegExp(r'^[A-Za-z0-9._:-]{1,128}$').hasMatch(value)) {
      return null;
    }
    return value;
  }

  static String? cleanMessage(Object? value) {
    if (value is! String) return null;
    final message = value.trim();
    if (message.isEmpty) return null;
    return message.length > 300 ? message.substring(0, 300) : message;
  }

  static String statusMessage(int status) => switch (status) {
        400 => 'The request could not be understood.',
        401 => 'Your credentials or session were rejected.',
        403 => 'You do not have permission to do that.',
        404 => 'The requested item was not found.',
        409 => 'The request conflicts with the current server state.',
        413 => 'The selected file is too large.',
        415 => 'The selected file type is not supported.',
        422 => 'Please check the information and try again.',
        429 => 'Too many attempts. Please wait and try again.',
        >= 500 => 'The server could not complete the request. Try again later.',
        _ => 'The server could not complete the request.',
      };
}
