import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';

import 'error_handler.dart';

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
    return failureError is DioException ? _responseCode(failureError) : null;
  }

  /// Maps thrown objects into a typed [Failure] for railway-style APIs.
  factory Failure.fromException(Object error, [StackTrace? stackTrace]) {
    if (error is Failure) return error;
    if (error is DioException) return _fromDio(error);

    final message = AppErrorHandler.format(error);
    return switch (error) {
      final Exception e
          when e.toString().contains('SocketException') ||
              e.toString().contains('Network') =>
        NetworkFailure(
          'Unable to reach the server. Check your connection and try again.',
          error: error,
        ),
      _ => UnknownFailure(message, error: error),
    };
  }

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

final class RequestCancelledFailure extends Failure {
  const RequestCancelledFailure(super.message, {super.error, super.requestId});
}

final class UnknownFailure extends Failure {
  const UnknownFailure(super.message, {super.error, super.requestId});
}

Failure _fromDio(DioException error) {
  if (error.error is Failure) return error.error! as Failure;
  final status = error.response?.statusCode;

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
      return RequestCancelledFailure('The request was cancelled.',
          error: error);
    case DioExceptionType.badResponse:
    case DioExceptionType.unknown:
      break;
  }

  if (status == null) {
    return NetworkFailure(
      'Unable to reach the server. Check your connection and try again.',
      error: error,
    );
  }

  final code = _responseCode(error);
  final requestId = _requestId(error);
  if (code == 'PASSWORD_CHANGE_REQUIRED') {
    return PasswordChangeRequiredFailure(
      _responseMessage(error) ?? 'Change the initial password to continue.',
      error: error,
      requestId: requestId,
    );
  }
  if (status == 410 || code == 'PLAYBACK_AUTHORIZATION_EXPIRED') {
    return AccessExpiredFailure(
      _responseMessage(error) ?? 'Playback authorization expired.',
      error: error,
      requestId: requestId,
    );
  }
  final message = _responseMessage(error) ?? _statusMessage(status);

  return switch (status) {
    400 => BadRequestFailure(message, error: error, requestId: requestId),
    401 => UnauthorizedFailure(message, error: error, requestId: requestId),
    403 => ForbiddenFailure(message, error: error, requestId: requestId),
    404 => NotFoundFailure(message, error: error, requestId: requestId),
    409 => ConflictFailure(message, error: error, requestId: requestId),
    413 => PayloadTooLargeFailure(message, error: error, requestId: requestId),
    415 =>
      UnsupportedMediaTypeFailure(message, error: error, requestId: requestId),
    422 => ValidationFailure(message,
        error: error, requestId: requestId, fieldErrors: _fieldErrors(error)),
    429 => RateLimitFailure(message, error: error, requestId: requestId),
    >= 500 => ServerFailure(message, error: error, requestId: requestId),
    _ => UnknownFailure(message, error: error, requestId: requestId),
  };
}

final class AccessExpiredFailure extends Failure {
  const AccessExpiredFailure(super.message, {super.error, super.requestId});
}

String? _requestId(DioException error) {
  final header = error.response?.headers.value('x-request-id');
  final data = error.response?.data;
  final bodyValue = data is Map ? data['request_id'] : null;
  final value = header ?? (bodyValue is String ? bodyValue : null);
  if (value == null || !RegExp(r'^[A-Za-z0-9._:-]{1,128}$').hasMatch(value)) {
    return null;
  }
  return value;
}

/// Reads a 422 field bag. Laravel's default key is `errors`; this API uses
/// `error`. A map whose values are not message lists (for example
/// `{"code": "..."}`) is not a field bag.
Map<String, List<String>> _fieldErrors(DioException error) {
  final data = error.response?.data;
  if (data is! Map) return const {};
  for (final key in const ['error', 'errors']) {
    final bag = data[key];
    if (bag is! Map) continue;
    final parsed = <String, List<String>>{};
    for (final entry in bag.entries) {
      final value = entry.value;
      if (value is String) {
        parsed['${entry.key}'] = [value];
      } else if (value is Iterable) {
        final messages =
            value.whereType<String>().map(_cleanMessage).nonNulls.toList();
        if (messages.isNotEmpty) parsed['${entry.key}'] = messages;
      }
    }
    // `{"code": "INVALID_CREDENTIALS"}` is a machine code, not a field bag.
    if (parsed.length == 1 && parsed.containsKey('code')) continue;
    if (parsed.isNotEmpty) return parsed;
  }
  return const {};
}

String? _responseCode(DioException error) {
  final data = error.response?.data;
  if (data is! Map) return null;
  if (data['code'] is String) return data['code'] as String;
  final errorBody = data['error'];
  if (errorBody is Map && errorBody['code'] is String) {
    return errorBody['code'] as String;
  }
  return null;
}

String? _responseMessage(DioException error) {
  final data = error.response?.data;
  if (data is String) return _cleanMessage(data);

  if (data is Map) {
    for (final key in const ['message', 'error']) {
      final value = data[key];
      final message = _cleanMessage(value);
      if (message != null) return message;
    }

    final errors = data['errors'];
    if (errors is Map) {
      for (final value in errors.values) {
        final message = _cleanMessage(value);
        if (message != null) return message;
        if (value is Iterable) {
          for (final item in value) {
            final nested = _cleanMessage(item);
            if (nested != null) return nested;
          }
        }
      }
    }
  }

  return null;
}

String? _cleanMessage(Object? value) {
  if (value is! String) return null;
  final message = value.trim();
  if (message.isEmpty) return null;
  return message.length > 300 ? message.substring(0, 300) : message;
}

String _statusMessage(int status) => switch (status) {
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
