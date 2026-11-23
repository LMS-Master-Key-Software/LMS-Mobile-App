import 'dart:typed_data';

import 'package:cources/src/features/dental/data/repositories/api_academy_repositories.dart';
import 'package:cources/src/features/dental/presentation/bloc/level_progress_cubit.dart';
import 'package:cources/src/services/api/academy_dto.dart';
import 'package:cources/src/services/api/api_contract.dart';
import 'package:cources/src/services/api/api_runtime.dart';
import 'package:cources/src/services/api/backend_api_client.dart';
import 'package:cources/src/services/api/learning_api_service.dart';
import 'package:cources/src/utils/api_error_mapper.dart';
import 'package:cources/src/utils/async_state.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.respond);

  final (int, String) Function(RequestOptions) respond;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, body) = respond(options);
    return ResponseBody.fromString(body, status, headers: {
      Headers.contentTypeHeader: ['application/json'],
    });
  }

  @override
  void close({bool force = false}) {}
}

BackendApiClient _client(_Adapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
  dio.httpClientAdapter = adapter;
  return BackendApiClient(
    dio: dio,
    runtime: const ApiRuntime(
      mode: ApiRuntimeMode.real,
      baseUrl: 'https://api.example.test',
    ),
  );
}

LearningApiService _service(_Adapter adapter) =>
    LearningApiService(_client(adapter));

const _inProgressBody = '{"data":{"status":"in_progress",'
    '"started_at":"2026-11-01T09:15:00Z","completed_at":null,'
    '"release_version":1}}';

const _completedBody = '{"data":{"status":"completed",'
    '"started_at":"2026-11-01T09:15:00Z",'
    '"completed_at":"2026-11-12T17:40:00Z","release_version":1}}';

void main() {
  group('POST /v1/levels/{level}/start', () {
    test('hits the documented path with POST', () async {
      final adapter = _Adapter((_) => (200, _inProgressBody));
      await _service(adapter).startLevel('level-1');

      expect(adapter.requests.single.path, '/v1/levels/level-1/start');
      expect(adapter.requests.single.method, 'POST');
      expect(ApiContract.levelStart('level-1'), '/v1/levels/level-1/start');
    });

    test('accepts 200 OK — the endpoint never answers 201', () async {
      final adapter = _Adapter((_) => (200, _inProgressBody));
      final result = await _service(adapter).startLevel('level-1');

      final progress = result.getRight().toNullable();
      expect(progress, isNotNull);
      expect(progress!.status, LevelProgressStatus.inProgress);
      expect(progress.isInProgress, isTrue);
      expect(progress.isCompleted, isFalse);
      expect(progress.completedAt, isNull);
      expect(progress.releaseVersion, 1);
      expect(progress.startedAt, DateTime.parse('2026-11-01T09:15:00Z'));
    });

    test('is idempotent: repeated calls return the same pinned progress',
        () async {
      final adapter = _Adapter((_) => (200, _inProgressBody));
      final service = _service(adapter);

      final first =
          (await service.startLevel('level-1')).getRight().toNullable();
      final second =
          (await service.startLevel('level-1')).getRight().toNullable();
      final third =
          (await service.startLevel('level-1')).getRight().toNullable();

      expect(adapter.requests.length, 3);
      for (final progress in [first, second, third]) {
        expect(progress!.startedAt, first!.startedAt);
        expect(progress.releaseVersion, first.releaseVersion);
        expect(progress.status, first.status);
      }
    });

    test('a newer published release never moves an existing pin', () async {
      // The server keeps answering release_version 1 even after v2 is
      // published, so the app has nothing to prompt the candidate about.
      final adapter = _Adapter((_) => (200, _inProgressBody));
      final service = _service(adapter);

      final before =
          (await service.startLevel('level-1')).getRight().toNullable();
      final after =
          (await service.startLevel('level-1')).getRight().toNullable();

      expect(before!.releaseVersion, 1);
      expect(after!.releaseVersion, before.releaseVersion);
    });

    test('409 LEVEL_NOT_AVAILABLE becomes LevelNotAvailableFailure', () async {
      final adapter = _Adapter((_) => (
            409,
            '{"message":"This Level has no published release.",'
                '"error":{"code":"${ApiErrorCode.levelNotAvailable}"}}'
          ));

      final failure = (await _service(adapter).startLevel('level-1'))
          .getLeft()
          .toNullable();

      expect(failure, isA<LevelNotAvailableFailure>());
      expect(failure!.message, 'This Level has no published release.');
    });

    test('403 LEVEL_ACCESS_DENIED becomes LevelAccessDeniedFailure', () async {
      final adapter = _Adapter((_) => (
            403,
            '{"message":"Level access is denied.",'
                '"error":{"code":"${ApiErrorCode.levelAccessDenied}"}}'
          ));

      final failure = (await _service(adapter).startLevel('level-1'))
          .getLeft()
          .toNullable();

      expect(failure, isA<LevelAccessDeniedFailure>());
      expect(failure!.message, 'Level access is denied.');
    });

    test('an invalid level id is rejected before any request', () async {
      final adapter = _Adapter((_) => (200, _inProgressBody));
      final failure = (await _service(adapter).startLevel('../etc/passwd'))
          .getLeft()
          .toNullable();

      expect(failure, isA<ValidationFailure>());
      expect(adapter.requests, isEmpty);
    });
  });

  group('GET /v1/levels/{level}/progress', () {
    test('hits the documented path with GET', () async {
      final adapter = _Adapter((_) => (200, _inProgressBody));
      await _service(adapter).getLevelProgress('level-1');

      expect(adapter.requests.single.path, '/v1/levels/level-1/progress');
      expect(adapter.requests.single.method, 'GET');
      expect(
        ApiContract.levelProgress('level-1'),
        '/v1/levels/level-1/progress',
      );
    });

    test('`data: null` means NOT STARTED and is not an error', () async {
      final adapter = _Adapter((_) => (200, '{"data":null}'));
      final result = await _service(adapter).getLevelProgress('level-1');

      expect(result.isRight(), isTrue, reason: 'no pin yet is a valid answer');
      expect(result.getRight().toNullable(), isNull);
    });

    test('an in-progress level reports its start and release', () async {
      final adapter = _Adapter((_) => (200, _inProgressBody));
      final progress = (await _service(adapter).getLevelProgress('level-1'))
          .getRight()
          .toNullable();

      expect(progress, isNotNull);
      expect(progress!.isCompleted, isFalse);
      expect(progress.completedAt, isNull);
    });

    test('a completed level reports completed_at', () async {
      final adapter = _Adapter((_) => (200, _completedBody));
      final progress = (await _service(adapter).getLevelProgress('level-1'))
          .getRight()
          .toNullable();

      expect(progress, isNotNull);
      expect(progress!.status, LevelProgressStatus.completed);
      expect(progress.isCompleted, isTrue);
      expect(progress.completedAt, DateTime.parse('2026-11-12T17:40:00Z'));
    });

    test('a missing started_at keeps the pin instead of failing', () async {
      // Neither field is in a published schema. `status` is what this payload
      // exists to carry, so a thin response must not throw the completion
      // signal away with the timestamp.
      final adapter = _Adapter((_) =>
          (200, '{"data":{"status":"in_progress","release_version":1}}'));
      final progress = (await _service(adapter).getLevelProgress('level-1'))
          .getRight()
          .toNullable();

      expect(progress, isNotNull);
      expect(progress!.status, LevelProgressStatus.inProgress);
      expect(progress.startedAt, isNull);
    });

    test('a completed pin survives with nothing but its status', () async {
      final adapter = _Adapter((_) => (200, '{"data":{"status":"completed"}}'));
      final progress = (await _service(adapter).getLevelProgress('level-1'))
          .getRight()
          .toNullable();

      expect(progress!.isCompleted, isTrue);
      expect(progress.startedAt, isNull);
      expect(progress.releaseVersion, 0);
    });

    test('an unknown status degrades instead of throwing', () async {
      final adapter = _Adapter((_) => (
            200,
            '{"data":{"status":"something_new",'
                '"started_at":"2026-11-01T09:15:00Z","release_version":2}}'
          ));
      final progress = (await _service(adapter).getLevelProgress('level-1'))
          .getRight()
          .toNullable();

      expect(progress!.status, LevelProgressStatus.unknown);
      expect(progress.isCompleted, isFalse,
          reason: 'an unknown status must never read as completed');
      expect(progress.releaseVersion, 2);
    });
  });

  group('LevelProgressDto.fromEnvelope', () {
    test('a null body is "not started"', () {
      expect(LevelProgressDto.fromEnvelope(null), isNull);
    });

    test('an explicit data:null is "not started"', () {
      expect(LevelProgressDto.fromEnvelope({'data': null}), isNull);
    });

    test('an unwrapped object is still parsed', () {
      final progress = LevelProgressDto.fromEnvelope({
        'status': 'completed',
        'started_at': '2026-11-01T09:15:00Z',
        'completed_at': '2026-11-12T17:40:00Z',
        'release_version': 3,
      });
      expect(progress!.isCompleted, isTrue);
      expect(progress.releaseVersion, 3);
    });
  });

  group('LevelProgressCubit', () {
    test('start pins the level and exposes the progress', () async {
      final adapter = _Adapter((_) => (200, _inProgressBody));
      final cubit =
          LevelProgressCubit(ApiLearningCatalogRepository(_client(adapter)));
      addTearDown(cubit.close);

      await cubit.start('level-1');

      expect(cubit.state, isA<RequestSuccess<LevelProgressDto?>>());
      expect(cubit.progress, isNotNull);
      expect(cubit.isCompleted, isFalse);
      expect(cubit.levelId, 'level-1');
    });

    test('refresh reports completion when the server says so', () async {
      final adapter = _Adapter((_) => (200, _completedBody));
      final cubit =
          LevelProgressCubit(ApiLearningCatalogRepository(_client(adapter)));
      addTearDown(cubit.close);

      final progress = await cubit.refresh('level-1');

      expect(progress, isNotNull);
      expect(progress!.isCompleted, isTrue);
      expect(cubit.isCompleted, isTrue);
      expect(progress.completedAt, isNotNull);
    });

    test('refresh on an unstarted level yields null, not a failure', () async {
      final adapter = _Adapter((_) => (200, '{"data":null}'));
      final cubit =
          LevelProgressCubit(ApiLearningCatalogRepository(_client(adapter)));
      addTearDown(cubit.close);

      final progress = await cubit.refresh('level-1');

      expect(progress, isNull);
      expect(cubit.state, isA<RequestSuccess<LevelProgressDto?>>());
      expect(cubit.failure, isNull);
      expect(cubit.isCompleted, isFalse);
    });

    test('a denied level surfaces the typed failure', () async {
      final adapter = _Adapter((_) => (
            403,
            '{"message":"Level access is denied.",'
                '"error":{"code":"${ApiErrorCode.levelAccessDenied}"}}'
          ));
      final cubit =
          LevelProgressCubit(ApiLearningCatalogRepository(_client(adapter)));
      addTearDown(cubit.close);

      await cubit.start('level-1');

      expect(cubit.state, isA<RequestFailure<LevelProgressDto?>>());
      expect(cubit.failure, isA<LevelAccessDeniedFailure>());
    });

    test('concurrent starts for the same level are collapsed', () async {
      final adapter = _Adapter((_) => (200, _inProgressBody));
      final cubit =
          LevelProgressCubit(ApiLearningCatalogRepository(_client(adapter)));
      addTearDown(cubit.close);

      await Future.wait([
        cubit.start('level-1'),
        cubit.start('level-1'),
        cubit.start('level-1'),
      ]);

      expect(adapter.requests.length, 1);
    });
  });
}
