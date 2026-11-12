import 'dart:typed_data';

import 'package:cources/src/features/assessments/data/repositories/api_assessment_repository.dart';
import 'package:cources/src/services/api/api_runtime.dart';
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

ApiAssessmentRepository _repository(_Adapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
  dio.httpClientAdapter = adapter;
  final client = BackendApiClient(
    dio: dio,
    runtime: const ApiRuntime(
      mode: ApiRuntimeMode.real,
      baseUrl: 'https://api.example.test',
    ),
  );
  return ApiAssessmentRepository(client);
}

void main() {
  test('uses the assessment and attempt paths from the contract', () async {
    final adapter = _Adapter((request) {
      if (request.path.endsWith('/attempts')) {
        return (
          201,
          '{"data":{"id":"55","assessment_id":"9","status":"in_progress","questions":[{"id":"s1","question_id":77,"prompt":"Q","options":[{"id":1,"label":"A"},{"id":2,"label":"B"}]}]}}'
        );
      }
      if (request.path.endsWith('/review')) {
        return (
          409,
          '{"message":"Review is locked.","error":{"code":"REVIEW_NOT_AVAILABLE"}}'
        );
      }
      if (request.path.endsWith('/result')) {
        return (
          200,
          '{"data":{"attempt_id":"55","passed":true,"percentage":"80.00","score":4,"total":5}}'
        );
      }
      return (
        200,
        '{"data":{"id":"9","title":"Final","type":"level_final","review_policy":"after_pass_or_exhausted"}}'
      );
    });
    final repository = _repository(adapter);

    final assessment = await repository.assessment('9');
    expect(assessment.getRight().toNullable()?.title, 'Final');
    expect(adapter.requests.last.method, 'GET');
    expect(adapter.requests.last.path, '/v1/assessments/9');

    final attempt = await repository.startAttempt('9');
    expect(attempt.getRight().toNullable()?.id, '55');
    expect(adapter.requests.last.method, 'POST');
    expect(adapter.requests.last.path, '/v1/assessments/9/attempts');

    final answer = await repository.saveAnswer(
      attemptId: '55',
      questionId: 77,
      optionId: 2,
    );
    expect(answer.isRight(), isTrue);
    expect(adapter.requests.last.method, 'PUT');
    expect(adapter.requests.last.path, '/v1/attempts/55/answers/77');
    expect(adapter.requests.last.data, {
      'selected_option_ids': [2],
    });

    final submitted = await repository.submitAttempt('55');
    expect(submitted.isRight(), isTrue);
    expect(adapter.requests.last.method, 'POST');
    expect(adapter.requests.last.path, '/v1/attempts/55/submit');

    final result = await repository.result('55');
    expect(result.getRight().toNullable()?.percentage, 80);
    expect(adapter.requests.last.path, '/v1/attempts/55/result');

    final review = await repository.review('55');
    final failure = review.getLeft().toNullable();
    expect(failure, isA<ConflictFailure>());
    expect(failure?.code, 'REVIEW_NOT_AVAILABLE');
    expect(adapter.requests.last.path, '/v1/attempts/55/review');
  });

  test('rejects unsafe identifiers without sending a request', () async {
    final adapter = _Adapter((_) => (200, '{"data":{}}'));
    final repository = _repository(adapter);

    final result = await repository.assessment('../secret');
    expect(result.getLeft().toNullable(), isA<ValidationFailure>());
    expect(adapter.requests, isEmpty);
  });
}
