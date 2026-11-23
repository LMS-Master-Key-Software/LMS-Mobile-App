import 'package:cources/src/utils/api_error_mapper.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Builds a Dio error the way the backend actually answers: a status, an
/// `error.code` machine code and a human `message`.
DioException _dioError({
  required int status,
  String? code,
  String? message,
  Map<String, Object?>? extraBody,
  Map<String, List<String>>? headers,
}) {
  final options = RequestOptions(path: '/v1/anything');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<Object?>(
      requestOptions: options,
      statusCode: status,
      headers: headers == null ? null : Headers.fromMap(headers),
      data: {
        if (message != null) 'message': message,
        if (code != null) 'error': {'code': code},
        ...?extraBody,
      },
    ),
  );
}

void main() {
  group('every documented error code maps to its own failure', () {
    // Mirrors the backend error table one row at a time. If a row is dropped
    // or renamed, exactly one of these fails.
    final rows = <({
      String name,
      int status,
      String code,
      Type expected,
    })>[
      (
        name: 'ACCOUNT_SUSPENDED',
        status: 403,
        code: ApiErrorCode.accountSuspended,
        expected: AccountSuspendedFailure,
      ),
      (
        name: 'DEVICE_RESET_REQUIRED',
        status: 409,
        code: ApiErrorCode.deviceResetRequired,
        expected: DeviceResetRequiredFailure,
      ),
      (
        name: 'PASSWORD_CHANGE_REQUIRED',
        status: 403,
        code: ApiErrorCode.passwordChangeRequired,
        expected: PasswordChangeRequiredFailure,
      ),
      (
        name: 'LEVEL_NOT_AVAILABLE',
        status: 409,
        code: ApiErrorCode.levelNotAvailable,
        expected: LevelNotAvailableFailure,
      ),
      (
        name: 'LEVEL_ACCESS_DENIED',
        status: 403,
        code: ApiErrorCode.levelAccessDenied,
        expected: LevelAccessDeniedFailure,
      ),
      (
        name: 'CONTENT_NOT_AVAILABLE',
        status: 404,
        code: ApiErrorCode.contentNotAvailable,
        expected: ContentNotAvailableFailure,
      ),
      (
        name: 'ASSESSMENT_NOT_AVAILABLE',
        status: 404,
        code: ApiErrorCode.assessmentNotAvailable,
        expected: AssessmentNotAvailableFailure,
      ),
      (
        name: 'UNAUTHENTICATED',
        status: 401,
        code: ApiErrorCode.unauthenticated,
        expected: UnauthorizedFailure,
      ),
      (
        name: 'PLAYBACK_AUTHORIZATION_EXPIRED',
        status: 403,
        code: ApiErrorCode.playbackAuthorizationExpired,
        expected: AccessExpiredFailure,
      ),
    ];

    for (final row in rows) {
      test('${row.name} (${row.status}) -> ${row.expected}', () {
        final failure = ApiErrorMapper.fromDio(_dioError(
          status: row.status,
          code: row.code,
          message: 'Server said something specific.',
        ));

        expect(failure.runtimeType, row.expected);
        // The backend's own wording must survive: that is the whole point of
        // the contract, and what the team complained was being swallowed.
        expect(failure.message, 'Server said something specific.');
        expect(failure.code, row.code);
      });
    }

    test('every code in ApiErrorCode.all is covered by a case or a test', () {
      final covered = {...rows.map((row) => row.code)};
      // REVIEW_NOT_AVAILABLE is read directly by the assessment UI through
      // `Failure.code` and intentionally has no dedicated failure type.
      covered.add(ApiErrorCode.reviewNotAvailable);
      expect(covered, containsAll(ApiErrorCode.all));
    });
  });

  group('the code wins over the status', () {
    test('ACCOUNT_SUSPENDED on an unexpected status still suspends', () {
      final failure = ApiErrorMapper.fromDio(_dioError(
        status: 401,
        code: ApiErrorCode.accountSuspended,
        message: 'Suspended.',
      ));
      expect(failure, isA<AccountSuspendedFailure>());
      expect(failure, isNot(isA<UnauthorizedFailure>()));
    });

    test('a lowercase code is still recognised', () {
      final failure = ApiErrorMapper.fromDio(_dioError(
        status: 403,
        code: 'level_access_denied',
        message: 'Denied.',
      ));
      expect(failure, isA<LevelAccessDeniedFailure>());
    });

    test('a code at the body root is read too', () {
      final failure = ApiErrorMapper.fromResponse(
        status: 409,
        code: ApiErrorCode.deviceResetRequired,
        message: 'Other device.',
      );
      expect(failure, isA<DeviceResetRequiredFailure>());
    });
  });

  group('fallbacks', () {
    test('a known code with no message uses actionable default copy', () {
      final failure = ApiErrorMapper.fromResponse(
        status: 409,
        code: ApiErrorCode.levelNotAvailable,
      );
      expect(failure, isA<LevelNotAvailableFailure>());
      expect(failure.message, 'This level has no published release.');
      expect(failure.message, isNot(contains('went wrong')));
    });

    test('an unknown code falls back to the plain status mapping', () {
      expect(
        ApiErrorMapper.fromResponse(status: 403, code: 'SOMETHING_NEW'),
        isA<ForbiddenFailure>(),
      );
      expect(
        ApiErrorMapper.fromResponse(status: 409, code: 'SOMETHING_NEW'),
        isA<ConflictFailure>(),
      );
      expect(ApiErrorMapper.fromResponse(status: 500), isA<ServerFailure>());
      expect(ApiErrorMapper.fromResponse(status: 429), isA<RateLimitFailure>());
      expect(
          ApiErrorMapper.fromResponse(status: 400), isA<BadRequestFailure>());
      expect(ApiErrorMapper.fromResponse(status: 404), isA<NotFoundFailure>());
    });

    test('410 without a code is still an expired access failure', () {
      expect(ApiErrorMapper.fromResponse(status: 410),
          isA<AccessExpiredFailure>());
    });
  });

  group('422 validation', () {
    test('field errors are extracted for per-field display', () {
      final failure = ApiErrorMapper.fromDio(_dioError(
        status: 422,
        message: 'The given data was invalid.',
        extraBody: {
          'errors': {
            'email': ['The email field is required.'],
            'password': ['The password must be at least 8 characters.'],
          },
        },
      ));

      expect(failure, isA<ValidationFailure>());
      final validation = failure as ValidationFailure;
      expect(validation.errorFor('email'), 'The email field is required.');
      expect(
        validation.errorFor('password'),
        'The password must be at least 8 characters.',
      );
      expect(validation.errorFor('missing'), isNull);
    });

    test('this API spells the bag `error`, which is also accepted', () {
      final failure = ApiErrorMapper.fromDio(_dioError(
        status: 422,
        extraBody: {
          'error': {
            'phone': ['The phone format is invalid.'],
          },
        },
      )) as ValidationFailure;

      expect(failure.errorFor('phone'), 'The phone format is invalid.');
    });

    test('a bare `{"code": ...}` is a machine code, not a field bag', () {
      final failure = ApiErrorMapper.fromDio(_dioError(
        status: 422,
        code: 'INVALID_CREDENTIALS',
        message: 'Invalid credentials.',
      )) as ValidationFailure;

      expect(failure.fieldErrors, isEmpty);
      expect(failure.code, 'INVALID_CREDENTIALS');
    });
  });

  group('transport errors never surface as server errors', () {
    test('timeouts map to TimeoutFailure', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      ]) {
        final failure = ApiErrorMapper.fromDio(DioException(
          requestOptions: RequestOptions(path: '/v1/x'),
          type: type,
        ));
        expect(failure, isA<TimeoutFailure>(), reason: '$type');
      }
    });

    test('connection and certificate errors map to NetworkFailure', () {
      for (final type in [
        DioExceptionType.connectionError,
        DioExceptionType.badCertificate,
      ]) {
        expect(
          ApiErrorMapper.fromDio(DioException(
            requestOptions: RequestOptions(path: '/v1/x'),
            type: type,
          )),
          isA<NetworkFailure>(),
          reason: '$type',
        );
      }
    });

    test('a cancelled request is not an error state', () {
      expect(
        ApiErrorMapper.fromDio(DioException(
          requestOptions: RequestOptions(path: '/v1/x'),
          type: DioExceptionType.cancel,
        )),
        isA<RequestCancelledFailure>(),
      );
    });

    test('a response-less bad response degrades to NetworkFailure', () {
      expect(
        ApiErrorMapper.fromDio(DioException(
          requestOptions: RequestOptions(path: '/v1/x'),
          type: DioExceptionType.badResponse,
        )),
        isA<NetworkFailure>(),
      );
    });
  });

  group('metadata', () {
    test('the request id is read from the header for support tickets', () {
      final failure = ApiErrorMapper.fromDio(_dioError(
        status: 500,
        message: 'Boom.',
        headers: {
          'x-request-id': ['req-12345'],
        },
      ));
      expect(failure.requestId, 'req-12345');
    });

    test('a malformed request id is dropped rather than shown', () {
      final failure = ApiErrorMapper.fromDio(_dioError(
        status: 500,
        message: 'Boom.',
        extraBody: {'request_id': 'not a valid id!! <script>'},
      ));
      expect(failure.requestId, isNull);
    });

    test('an over-long message is truncated before it reaches the UI', () {
      final failure = ApiErrorMapper.fromDio(_dioError(
        status: 500,
        message: 'x' * 500,
      ));
      expect(failure.message.length, 300);
    });
  });

  group('Failure.fromException delegates to the mapper', () {
    test('a Dio error goes through the same mapping', () {
      final failure = Failure.fromException(_dioError(
        status: 403,
        code: ApiErrorCode.accountSuspended,
        message: 'Suspended.',
      ));
      expect(failure, isA<AccountSuspendedFailure>());
    });

    test('an existing failure is passed through untouched', () {
      const original = ValidationFailure('Already typed.');
      expect(Failure.fromException(original), same(original));
    });

    test('a socket error is treated as a network problem', () {
      final failure = Failure.fromException(
        Exception('SocketException: Failed host lookup'),
      );
      expect(failure, isA<NetworkFailure>());
    });
  });
}
