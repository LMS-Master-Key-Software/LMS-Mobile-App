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

void main() {
  group('SaveAttemptAnswerRequest enforces exactly one option', () {
    test('a single option is accepted and serialized as a list', () {
      final request = SaveAttemptAnswerRequest(selectedOptionIds: const [42]);

      expect(request.selectedOptionIds, [42]);
      expect(request.toJson(), {
        'selected_option_ids': [42],
      });
    });

    test('an empty selection is rejected locally', () {
      expect(
        () => SaveAttemptAnswerRequest(selectedOptionIds: const []),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('two options are rejected locally', () {
      expect(
        () => SaveAttemptAnswerRequest(selectedOptionIds: const [1, 2]),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('a negative option id is rejected locally', () {
      expect(
        () => SaveAttemptAnswerRequest(selectedOptionIds: const [-1]),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('the list is unmodifiable once built', () {
      final request = SaveAttemptAnswerRequest(selectedOptionIds: const [7]);
      expect(
        () => request.selectedOptionIds.add(8),
        throwsUnsupportedError,
      );
    });
  });

  group('the service refuses an invalid selection before hitting the API', () {
    test('an empty selection never reaches the network', () async {
      final adapter = _Adapter((_) => (200, '{}'));

      final failure = (await _service(adapter).saveAnswer(
        attemptId: 'attempt-1',
        questionId: 10,
        optionIds: const [],
      ))
          .getLeft()
          .toNullable();

      expect(failure, isA<ValidationFailure>());
      expect(adapter.requests, isEmpty,
          reason: 'an invalid answer must not be sent');
    });

    test('a multi-select selection never reaches the network', () async {
      final adapter = _Adapter((_) => (200, '{}'));

      final failure = (await _service(adapter).saveAnswer(
        attemptId: 'attempt-1',
        questionId: 10,
        optionIds: const [1, 2],
      ))
          .getLeft()
          .toNullable();

      expect(failure, isA<ValidationFailure>());
      expect(adapter.requests, isEmpty);
    });

    test('a valid answer is PUT to the documented attempt path', () async {
      final adapter = _Adapter((_) => (200, '{}'));

      final result = await _service(adapter).saveAnswer(
        attemptId: 'attempt-1',
        questionId: 10,
        optionIds: const [3],
      );

      expect(result.isRight(), isTrue);
      final request = adapter.requests.single;
      expect(request.method, 'PUT');
      expect(request.path, '/v1/attempts/attempt-1/answers/10');
      expect(request.data, {
        'selected_option_ids': [3],
      });
    });
  });
}
