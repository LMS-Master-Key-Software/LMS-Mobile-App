import 'dart:typed_data';

import 'package:cources/src/features/dental/data/repositories/api_academy_repositories.dart';
import 'package:cources/src/features/dental/data/repositories/api_candidate_backend_repository.dart';
import 'package:cources/src/features/auth/data/repositories/account_state_repository.dart';
import 'package:cources/src/middleware/auth_token_interceptor.dart';
import 'package:cources/src/features/profile/presentation/bloc/notification_preferences_cubit.dart';
import 'package:cources/src/features/profile/data/repositories/api_account_requests_repository.dart';
import 'package:cources/src/services/api/api_dto.dart';
import 'package:cources/src/services/api/api_runtime.dart';
import 'package:cources/src/services/api/backend_api_client.dart';
import 'package:cources/src/services/api/candidate_api_gateway.dart';
import 'package:cources/src/services/api_token_provider.dart';
import 'package:cources/src/services/device_identity_service.dart';
import 'package:cources/src/services/installation_secret_service.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _Token implements ApiTokenProvider {
  _Token(this.value);
  String? value;
  int rejections = 0;

  @override
  Future<String?> token() async => value;

  @override
  Future<void> onUnauthorized() async {
    rejections++;
  }
}

class _Device implements DeviceIdentityService {
  @override
  Future<String?> getInstallId() async => 'device-1';
  @override
  String get platform => 'test';
}

class _InstallationSecret implements InstallationSecretService {
  static const secret =
      'fedcba9876543210fedcba9876543210fedcba9876543210fedcba9876543210';

  @override
  Future<String> getSecret() async => secret;
}

class _Adapter implements HttpClientAdapter {
  _Adapter(this.respond);
  final (int, String) Function(RequestOptions) respond;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    final (status, body) = respond(options);
    return ResponseBody.fromString(body, status, headers: {
      Headers.contentTypeHeader: ['application/json']
    });
  }

  @override
  void close({bool force = false}) {}
}

BackendApiClient _client(_Adapter adapter,
    {ApiRuntimeMode mode = ApiRuntimeMode.real, _Token? token}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
  dio.httpClientAdapter = adapter;
  dio.interceptors.add(AuthTokenInterceptor(
      tokenProvider: token ?? _Token(null),
      deviceIdentity: _Device(),
      installationSecret: _InstallationSecret()));
  return BackendApiClient(
      dio: dio, runtime: ApiRuntime(mode: mode, baseUrl: dio.options.baseUrl));
}

void main() {
  group('lecture asks', () {
    const listBody = '{"message":"Lecture asks retrieved successfully.",'
        '"data":[{"id":42,"body":"What is the difference between X and Y?",'
        '"created_at":"2026-11-24T08:15:30+00:00",'
        '"author":{"id":7,"name":"Ahmed Ali"}}],'
        '"meta":{"total_Items":21,"items_Per_Page":20,"Items_in_page":20,'
        '"current_Page":1,"last_Page":2,'
        '"next_pageUrl":"https://x/api/v1/lectures/5/asks?page=2",'
        '"previous_pageUrl":null}}';

    test('the list reads the delivered page shape and meta spelling',
        () async {
      final adapter = _Adapter((_) => (200, listBody));
      final repository = ApiLectureAskRepository(_client(adapter));

      final result = await repository.asks('5', page: 2);
      final page = result.getRight().toNullable();

      expect(adapter.requests.single.method, 'GET');
      expect(adapter.requests.single.path, '/v1/lectures/5/asks');
      expect(adapter.requests.single.queryParameters, {'page': 2});
      expect(page, isNotNull);
      expect(page!.items.single.id, '42');
      expect(page.items.single.authorName, 'Ahmed Ali');
      expect(page.items.single.authorId, '7');
      expect(page.items.single.askedAt, isNotNull);
      // `meta` spells these `current_Page` / `last_Page` / `total_Items`.
      expect(page.currentPage, 1);
      expect(page.lastPage, 2);
      expect(page.total, 21);
      expect(page.hasMore, isTrue);
    });

    test('an empty lecture is an empty success, not a failure', () async {
      final adapter = _Adapter((_) => (
            200,
            '{"message":"Lecture asks retrieved successfully.","data":[],'
                '"meta":{"total_Items":0,"items_Per_Page":20,'
                '"Items_in_page":0,"current_Page":1,"last_Page":1,'
                '"next_pageUrl":null,"previous_pageUrl":null}}'
          ));
      final repository = ApiLectureAskRepository(_client(adapter));

      final page = (await repository.asks('5')).getRight().toNullable();

      expect(page?.items, isEmpty);
      expect(page?.total, 0);
      expect(page?.hasMore, isFalse);
    });

    test('a page below 1 is never sent to the server', () async {
      final adapter = _Adapter((_) => (200, listBody));
      final repository = ApiLectureAskRepository(_client(adapter));

      await repository.asks('5', page: 0);

      expect(adapter.requests.single.queryParameters, {'page': 1});
    });

    test('creating an ask posts the trimmed body and reads the created ask',
        () async {
      final adapter = _Adapter((_) => (
            201,
            '{"message":"Lecture ask created successfully.",'
                '"data":{"id":43,"body":"What is the difference?",'
                '"created_at":"2026-11-24T08:20:11+00:00",'
                '"author":{"id":7,"name":"Ahmed Ali"}}}'
          ));
      final repository = ApiLectureAskRepository(_client(adapter));

      final created = (await repository.submitAsk('5', '  What is it?  '))
          .getRight()
          .toNullable();

      expect(adapter.requests.single.method, 'POST');
      expect(adapter.requests.single.path, '/v1/lectures/5/asks');
      expect(adapter.requests.single.data, {'body': 'What is it?'});
      expect(created?.id, '43');
      expect(created?.authorName, 'Ahmed Ali');
    });

    test('a blank or over-long body never reaches the rate-limited endpoint',
        () async {
      final adapter = _Adapter((_) => (201, '{"data":{}}'));
      final repository = ApiLectureAskRepository(_client(adapter));

      final blank = await repository.submitAsk('5', '   ');
      final tooLong = await repository.submitAsk('5', 'x' * 2001);

      expect(blank.getLeft().toNullable(), isA<ValidationFailure>());
      expect(tooLong.getLeft().toNullable(), isA<ValidationFailure>());
      expect(adapter.requests, isEmpty);
    });

    test('the documented errors map to their failures', () async {
      Future<Failure?> failureFor(int status, String body) async {
        final repository =
            ApiLectureAskRepository(_client(_Adapter((_) => (status, body))));
        return (await repository.asks('5')).getLeft().toNullable();
      }

      expect(
        await failureFor(403, '{"message":"Level access is denied.",'
            '"error":{"code":"LEVEL_ACCESS_DENIED"}}'),
        isA<LevelAccessDeniedFailure>(),
      );
      expect(
        await failureFor(404, '{"message":"Not published.",'
            '"error":{"code":"CONTENT_NOT_AVAILABLE"}}'),
        isA<ContentNotAvailableFailure>(),
      );
      expect(
        await failureFor(409, '{"message":"Device changed.",'
            '"error":{"code":"DEVICE_RESET_REQUIRED"}}'),
        isA<DeviceResetRequiredFailure>(),
      );
      // A missing lecture answers 404 with `error: null` and Laravel's own
      // model message.
      expect(
        await failureFor(404, '{"message":"No query results.","error":null}'),
        isA<NotFoundFailure>(),
      );
      expect(
        await failureFor(401, '{"message":"Unauthenticated."}'),
        isA<UnauthorizedFailure>(),
      );
      expect(
        await failureFor(422, '{"message":"The page field must be an integer.",'
            '"error":{"page":["The page field must be an integer."]}}'),
        isA<ValidationFailure>(),
      );
      expect(
        await failureFor(429, '{"message":"Too Many Attempts.","error":null}'),
        isA<RateLimitFailure>(),
      );
    });
  });

  test('profile completion submits nullable fields without client approval',
      () async {
    final adapter = _Adapter((_) => (
          200,
          '{"data":{"is_newly_registered":false,"profile_complete":false}}'
        ));
    final repository = AccountStateRepository(client: _client(adapter));
    final result = await repository.completeProfile();
    final data = result.getRight().toNullable();
    expect(data?.profileComplete, isFalse);
    expect(adapter.requests.single.method, 'PATCH');
    // `/v1/candidate/profile` is not a route on this API; `/v1/me` is.
    expect(adapter.requests.single.path, '/v1/me');
    expect(adapter.requests.single.data, {
      'address': null,
      'city': null,
      'country': null,
    });
  });

  test('announcement and device DTOs validate server-owned state', () {
    final notification = ApiNotificationDto.fromJson({
      'id': 'exam-1',
      'title': 'Exam available',
      'body': 'Open your assigned module.',
      'category': 'exam',
      'created_at': '2026-11-03T09:00:00Z',
      'read_at': null,
    });
    expect(notification.category, 'exam');
    expect(notification.createdAt, isNotNull);
    expect(notification.read, isFalse);
    final announcement = ApiAnnouncementDto.fromJson({
      'id': 'announcement-1',
      'title': 'Schedule update',
      'body': 'The schedule changed.',
      'published_at': '2025-01-02T03:04:05Z',
    });
    expect(announcement.id, 'announcement-1');
    expect(announcement.publishedAt, isNotNull);

    final device = ApiDeviceDto.fromJson({
      'status': 'mismatch',
      'registered_device': {'name': 'Registered phone'},
      'bound_at': '2025-01-02T03:04:05Z',
      'reset_request': {'status': 'pending'},
    });
    expect(device.status, 'mismatch');
    expect(device.registeredDevice?['name'], 'Registered phone');
    expect(device.resetRequest?['status'], 'pending');

    expect(
      () => ApiDeviceDto.fromJson({'status': 'current', 'bound_at': 'invalid'}),
      throwsA(isA<ServerFailure>()),
    );
    expect(
      () => ApiAnnouncementDto.fromJson({'id': '', 'title': 'Invalid'}),
      throwsA(isA<ServerFailure>()),
    );
  });

  test('lecture and progress DTOs reject unsafe or malformed metadata', () {
    final lecture = ApiLectureDto.fromJson({
      'id': 'lecture-1',
      'title': 'Introduction',
      'duration_seconds': 600,
      'completed': false,
      'has_quiz': false,
    });
    expect(lecture.completed, isFalse);
    expect(lecture.hasQuiz, isFalse);
    expect(
      () => ApiLectureDto.fromJson({
        'id': 'lecture-1',
        'title': 'Introduction',
        'duration_seconds': 600,
      }),
      throwsA(isA<ServerFailure>()),
    );
    expect(
      () => ApiLectureProgressDto.fromJson({
        'position_seconds': -1,
        'completed': false,
      }),
      throwsA(isA<ServerFailure>()),
    );
  });

  test('bearer token provider contract injects token and device headers',
      () async {
    final adapter = _Adapter((_) => (200, '{"data":{"id":"candidate-1"}}'));
    final result = await _client(adapter, token: _Token('firebase-id-token'))
        .request('GET', '/v1/candidate/profile', decode: apiData);
    expect(result.getRight().toNullable()?['id'], 'candidate-1');
    expect(adapter.requests.single.headers['Authorization'],
        'Bearer firebase-id-token');
    expect(adapter.requests.single.headers['X-Device-Id'], 'device-1');
    expect(adapter.requests.single.headers['X-Installation-Secret'],
        _InstallationSecret.secret);
  });

  test('lecture progress sends watched time and accepts server confirmation',
      () async {
    final adapter = _Adapter((_) => (
          200,
          '{"data":{"position_seconds":90,"watched_seconds":65,'
              '"completed":false}}'
        ));
    final gateway = CandidateApiGateway(_client(adapter));
    final result = await gateway.saveLectureProgress(
      'course-1',
      'lecture-2',
      positionSeconds: 90,
      watchedSeconds: 65,
      completed: false,
    );

    expect(result.getRight().toNullable()?.watchedSeconds, 65);
    expect(adapter.requests.single.data, {
      'position_seconds': 90,
      'watched_seconds': 65,
      'completed': false,
    });
  });

  test('401 expires API session, 403 is forbidden without clearing it',
      () async {
    final token = _Token('token');
    final unauthorized = await _client(
            _Adapter((_) => (401, '{"message":"Unauthenticated"}')),
            token: token)
        .request('GET', '/private', decode: apiData);
    expect(unauthorized.getLeft().toNullable(), isA<UnauthorizedFailure>());
    expect(token.rejections, 1);
    final forbidden = await _client(
            _Adapter((_) => (403, '{"message":"Forbidden"}')),
            token: token)
        .request('GET', '/private', decode: apiData);
    expect(forbidden.getLeft().toNullable(), isA<ForbiddenFailure>());
    expect(token.rejections, 1);
  });

  test('release mode cannot use mock data or a missing API URL', () async {
    final release = ApiRuntime.fromEnvironment(
        values: {'API_MODE': 'mock', 'API_BASE_URL': ''}, debugBuild: false);
    expect(release.mode, ApiRuntimeMode.real);
    expect(
        const ApiRuntime(
                mode: ApiRuntimeMode.real, baseUrl: 'http://api.example.test')
            .isConfigured,
        isFalse);
    final adapter = _Adapter((_) => (200, '{}'));
    final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'))
      ..httpClientAdapter = adapter;
    final result = await BackendApiClient(dio: dio, runtime: release)
        .request('GET', '/private', decode: apiData);
    expect(result.getLeft().toNullable(), isA<BackendUnavailableFailure>());
    expect(adapter.requests, isEmpty);
  });

  test('pagination and entitlement response require valid schema', () {
    final page = ApiPage.parse({
      'data': [
        {
          'course_id': 'foundations',
          'status': 'active',
          'activated_at': '2026-10-01T00:00:00Z'
        }
      ],
      'meta': {'current_page': 1, 'last_page': 1, 'total': 1}
    }, ApiCourseEntitlementDto.fromJson);
    expect(page.items.single.courseId, 'foundations');
    expect(page.total, 1);
    expect(
        () => ApiCourseEntitlementDto.fromJson({
              'course_id': 'foundations',
              'status': 'active',
              'activated_at': '2026-10-01T00:00:00Z',
              'expires_at': 'invalid',
            }),
        throwsA(isA<ServerFailure>()));
    expect(() => ApiPage.parse({'data': <String, Object?>{}}, (item) => item),
        throwsA(isA<ServerFailure>()));
  });

  test('repository loads only server entitlements, never all level courses',
      () async {
    final adapter = _Adapter((options) {
      if (options.path.endsWith('/profile')) {
        return (
          200,
          '{"data":{"name":"Amina","email":"a@example.test","is_newly_registered":false,"profile_complete":true,"assigned_level":1}}'
        );
      }
      if (options.path.endsWith('/verification')) {
        return (200, '{"data":{"status":"approved","assigned_level":1}}');
      }
      return (
        200,
        '{"data":[{"course_id":"foundations",'
            '"status":"active","activated_at":"2026-10-01T00:00:00Z"}],'
            '"meta":{"current_page":1,"last_page":1,"total":1}}'
      );
    });
    final snapshot =
        await ApiCandidateBackendRepository(_client(adapter)).loadCandidate();
    final data = snapshot.getRight().toNullable();
    expect(data?.assignedLevel, 1);
    expect(data?.entitlements.keys, ['foundations']);
    expect(data?.entitlements.containsKey('assessment'), isFalse);
  });

  test('multipart upload cancellation and network failure are typed', () async {
    final adapter = _Adapter((_) => (200, '{"data":{"status":"pending"}}'));
    final client = _client(adapter);
    final cancelled = CancelToken()..cancel('user cancelled');
    final upload = await client.upload('/v1/candidate/verification/document',
        bytes: Uint8List.fromList([1, 2, 3]),
        filename: 'document.pdf',
        cancelToken: cancelled,
        decode: apiData);
    expect(upload.getLeft().toNullable(), isA<RequestCancelledFailure>());
    final networkDio = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
    networkDio.interceptors
        .add(InterceptorsWrapper(onRequest: (options, handler) {
      handler.reject(DioException(
          requestOptions: options, type: DioExceptionType.connectionError));
    }));
    final network = await BackendApiClient(
            dio: networkDio,
            runtime: const ApiRuntime(
                mode: ApiRuntimeMode.real, baseUrl: 'https://api.example.test'))
        .request('GET', '/v1/courses', decode: apiData);
    expect(network.getLeft().toNullable(), isA<NetworkFailure>());
  });

  test('account request receipts expose only identifiers returned by API',
      () async {
    final adapter = _Adapter((options) {
      if (options.path.endsWith('/support-requests')) {
        return (201, '{"data":{"ticket_id":"ticket-42","status":"received"}}');
      }
      return (201, '{"data":{"request_id":"reset-7","status":"pending"}}');
    });
    final repository =
        ApiAccountRequestsRepository(CandidateApiGateway(_client(adapter)));
    final support =
        await repository.submitSupportRequest('support', 'Please help');
    final reset = await repository.requestDeviceReset('New device');
    expect(support.getRight().toNullable()?.requestId, 'ticket-42');
    expect(reset.getRight().toNullable()?.requestId, 'reset-7');
    expect(reset.getRight().toNullable()?.status, 'pending');
    expect(
        adapter.requests
            .map((request) => request.data)
            .whereType<Map<Object?, Object?>>()
            .any((body) => body.values.contains('New device')),
        isTrue);
  });

  test('expired playback authorization maps to a dedicated failure', () async {
    final expired = await _client(_Adapter((_) => (
          410,
          '{"code":"PLAYBACK_AUTHORIZATION_EXPIRED",'
              '"message":"Playback expired"}'
        ))).request('POST', '/playback', decode: apiData);
    expect(expired.getLeft().toNullable(), isA<AccessExpiredFailure>());
  });

  test('real notification preferences use API and revert rejected changes',
      () async {
    var rejectSave = false;
    final adapter = _Adapter((options) {
      if (options.method == 'PUT' && rejectSave) {
        return (403, '{"message":"Forbidden"}');
      }
      return (
        200,
        '{"data":{"verification":true,"lectures":false,'
            '"quizzes":true,"discussions":true,"announcements":true}}'
      );
    });
    final cubit = NotificationPreferencesCubit(
        gateway: CandidateApiGateway(_client(adapter)),
        mode: ApiRuntimeMode.real);
    addTearDown(cubit.close);
    expect(cubit.canEdit, isFalse);
    await cubit.setEnabled('lectures', false);
    expect(adapter.requests, isEmpty);
    await cubit.refreshRemote();
    expect(cubit.canEdit, isTrue);
    expect(cubit.state['lectures'], isFalse);
    rejectSave = true;
    await cubit.setEnabled('lectures', true);
    expect(cubit.state['lectures'], isFalse);
    expect(cubit.remoteRequest.isFailure, isTrue);
    expect(cubit.canEdit, isFalse);
    expect(adapter.requests.map((request) => request.method),
        containsAll(['GET', 'PUT']));
  });

  test('request timeout maps to TimeoutFailure', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      handler.reject(DioException(
          requestOptions: options, type: DioExceptionType.connectionTimeout));
    }));
    final result = await BackendApiClient(
      dio: dio,
      runtime: const ApiRuntime(
          mode: ApiRuntimeMode.real, baseUrl: 'https://api.example.test'),
    ).request('GET', '/v1/courses', decode: apiData);
    expect(result.getLeft().toNullable(), isA<TimeoutFailure>());
  });
}
