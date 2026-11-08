import 'package:cources/src/utils/failure.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _responseError(
  int statusCode,
  Object? data, {
  DioExceptionType type = DioExceptionType.badResponse,
}) {
  final options = RequestOptions(path: '/auth/login');
  return DioException(
    requestOptions: options,
    response: Response<Object?>(
      requestOptions: options,
      statusCode: statusCode,
      data: data,
    ),
    type: type,
  );
}

void main() {
  group('Failure.fromException', () {
    test('maps a 401 response without leaking transport details', () {
      final failure = Failure.fromException(
        _responseError(401, {'message': 'Invalid credentials'}),
      );

      expect(failure, isA<UnauthorizedFailure>());
      expect(failure.message, 'Invalid credentials');
    });

    test('maps a 422 validation error and extracts the first field error', () {
      final failure = Failure.fromException(
        _responseError(422, {
          'message': 'The given data was invalid.',
          'errors': {
            'email': ['The email has already been taken.'],
          },
        }),
      );

      expect(failure, isA<ValidationFailure>());
      expect(failure.message, 'The given data was invalid.');
    });

    test('maps 403, 429 and 5xx responses to typed failures', () {
      expect(
        Failure.fromException(_responseError(403, null)),
        isA<ForbiddenFailure>(),
      );
      expect(
        Failure.fromException(_responseError(429, null)),
        isA<RateLimitFailure>(),
      );
      expect(
        Failure.fromException(_responseError(503, null)),
        isA<ServerFailure>(),
      );
    });

    test('maps the backend initial-password code to a typed failure', () {
      final failure = Failure.fromException(
        _responseError(403, {
          'message': 'Change the initial password before continuing.',
          'error': {'code': 'PASSWORD_CHANGE_REQUIRED'},
        }),
      );

      expect(failure, isA<PasswordChangeRequiredFailure>());
      expect(failure.message, contains('initial password'));
    });

    test('maps timeouts and dropped connections to safe failures', () {
      final options = RequestOptions(path: '/auth/me');
      final timeout = Failure.fromException(
        DioException(
          requestOptions: options,
          type: DioExceptionType.receiveTimeout,
        ),
      );
      final offline = Failure.fromException(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        ),
      );

      expect(timeout, isA<TimeoutFailure>());
      expect(offline, isA<NetworkFailure>());
      expect(timeout.message, isNot(contains('DioException')));
      expect(offline.message, isNot(contains('DioException')));
    });

    test('keeps an existing typed failure unchanged', () {
      const original = RateLimitFailure('Slow down');
      expect(Failure.fromException(original), same(original));
    });
  });
}
