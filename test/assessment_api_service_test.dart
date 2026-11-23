import 'dart:typed_data';

import 'package:cources/src/features/assessments/data/models/assessment_models.dart';
import 'package:cources/src/services/api/api_runtime.dart';
import 'package:cources/src/services/api/assessment_api_service.dart';
import 'package:cources/src/services/api/backend_api_client.dart';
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

AssessmentApiService _service(_Adapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
  dio.httpClientAdapter = adapter;
  return AssessmentApiService(BackendApiClient(
    dio: dio,
    runtime: const ApiRuntime(
      mode: ApiRuntimeMode.real,
      baseUrl: 'https://api.example.test',
    ),
  ));
}

const _attemptJson = '{"data":{"id":"55","assessment_id":"9",'
    '"status":"in_progress","questions":[{"id":"s1","question_id":77,'
    '"prompt":"Q","options":[{"id":1,"label":"A"},{"id":2,"label":"B"}]}]}}';

void main() {
  test('walks the assessment lifecycle with the contract paths', () async {
    final adapter = _Adapter((request) {
      if (request.path == '/v1/assessments/9') {
        return (
          200,
          '{"data":{"id":"9","title":"Final","type":"level_final",'
              '"review_policy":"after_pass_or_exhausted",'
              '"attempts_allowed":3,"attempts_remaining":2,'
              '"last_attempt_id":"55"}}'
        );
      }
      if (request.path == '/v1/assessments/9/attempts') {
        return (201, _attemptJson);
      }
      if (request.path == '/v1/attempts/55') {
        return (200, _attemptJson);
      }
      if (request.path == '/v1/attempts/55/answers/77') {
        return (200, '{"message":"Saved."}');
      }
      if (request.path == '/v1/attempts/55/submit') {
        return (200, '{"message":"Submitted."}');
      }
      if (request.path == '/v1/attempts/55/result') {
        return (
          200,
          '{"data":{"attempt_id":"55","passed":true,"percentage":"80.00",'
              '"score":4,"total":5}}'
        );
      }
      if (request.path == '/v1/attempts/55/review') {
        return (
          409,
          '{"message":"Review is locked.","error":{"code":"REVIEW_NOT_AVAILABLE"}}'
        );
      }
      return (404, '{"message":"Not found."}');
    });
    final service = _service(adapter);

    final overview = await service.getAssessment('9');
    expect(overview.getRight().toNullable()?.attemptsRemaining, 2);
    expect(overview.getRight().toNullable()?.lastAttemptId, '55');
    expect(adapter.requests.last.method, 'GET');
    expect(adapter.requests.last.path, '/v1/assessments/9');

    final started = await service.startOrResumeAttempt('9');
    expect(started.getRight().toNullable()?.id, '55');
    expect(adapter.requests.last.method, 'POST');
    expect(adapter.requests.last.path, '/v1/assessments/9/attempts');

    final attempt = await service.getAttempt('55');
    expect(attempt.getRight().toNullable()?.questions.single.questionId, 77);
    expect(adapter.requests.last.path, '/v1/attempts/55');

    final saved = await service.saveAnswer(
      attemptId: '55',
      questionId: 77,
      optionIds: [2],
    );
    expect(saved.isRight(), isTrue);
    expect(adapter.requests.last.method, 'PUT');
    expect(adapter.requests.last.path, '/v1/attempts/55/answers/77');
    expect(adapter.requests.last.data, {
      'selected_option_ids': [2],
    });

    final submitted = await service.submitAttempt('55');
    expect(submitted.isRight(), isTrue);
    expect(adapter.requests.last.method, 'POST');
    expect(adapter.requests.last.path, '/v1/attempts/55/submit');

    final result = await service.getResult('55');
    expect(result.getRight().toNullable()?.percentage, 80);
    expect(adapter.requests.last.path, '/v1/attempts/55/result');

    final review = await service.getReview('55');
    final failure = review.getLeft().toNullable();
    expect(failure, isA<ConflictFailure>());
    expect(failure?.code, 'REVIEW_NOT_AVAILABLE');
    expect(adapter.requests.last.path, '/v1/attempts/55/review');
  });

  test('enforces exactly one selected option', () async {
    final adapter = _Adapter((_) => (200, '{}'));
    final service = _service(adapter);

    final none = await service.saveAnswer(
      attemptId: '55',
      questionId: 77,
      optionIds: const [],
    );
    final many = await service.saveAnswer(
      attemptId: '55',
      questionId: 77,
      optionIds: const [1, 2],
    );

    expect(none.getLeft().toNullable(), isA<ValidationFailure>());
    expect(many.getLeft().toNullable(), isA<ValidationFailure>());
    expect(adapter.requests, isEmpty);
  });

  test('the request DTO rejects invalid selections', () {
    expect(
      () => SaveAttemptAnswerRequest(selectedOptionIds: const []),
      throwsA(isA<ValidationFailure>()),
    );
    expect(
      () => SaveAttemptAnswerRequest(selectedOptionIds: const [1, 2]),
      throwsA(isA<ValidationFailure>()),
    );
    expect(
      SaveAttemptAnswerRequest(selectedOptionIds: const [2]).toJson(),
      {
        'selected_option_ids': [2]
      },
    );
  });

  test('rejects unsafe identifiers without sending a request', () async {
    final adapter = _Adapter((_) => (200, '{"data":{}}'));
    final service = _service(adapter);

    final result = await service.getAssessment('../secret');

    expect(result.getLeft().toNullable(), isA<ValidationFailure>());
    expect(adapter.requests, isEmpty);
  });
}
