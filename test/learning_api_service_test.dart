import 'dart:typed_data';

import 'package:cources/src/services/api/api_runtime.dart';
import 'package:cources/src/services/api/backend_api_client.dart';
import 'package:cources/src/services/api/learning_api_service.dart';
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

LearningApiService _service(_Adapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
  dio.httpClientAdapter = adapter;
  return LearningApiService(BackendApiClient(
    dio: dio,
    runtime: const ApiRuntime(
      mode: ApiRuntimeMode.real,
      baseUrl: 'https://api.example.test',
    ),
  ));
}

void main() {
  test('uses the learning endpoints and parses level, module and lecture',
      () async {
    final adapter = _Adapter((request) {
      if (request.path == '/v1/my-levels') {
        return (
          200,
          '{"data":[{"id":"1","number":1,"title":"Foundations","modules":[]}]}'
        );
      }
      if (request.path == '/v1/levels/1') {
        return (
          200,
          '{"data":{"id":"1","number":1,"title":"Foundations","modules":[]}}'
        );
      }
      if (request.path == '/v1/modules/2') {
        return (200, '{"data":{"id":"2","title":"Module Two","lectures":[]}}');
      }
      if (request.path == '/v1/lectures/3') {
        return (
          200,
          '{"data":{"id":"3","title":"Lecture Three","duration_seconds":600}}'
        );
      }
      return (200, '{"data":{}}');
    });
    final service = _service(adapter);

    final levels = await service.getMyLevels();
    expect(levels.getRight().toNullable()?.single.title, 'Foundations');
    expect(adapter.requests.last.method, 'GET');
    expect(adapter.requests.last.path, '/v1/my-levels');

    final level = await service.getLevelDetails('1');
    expect(level.getRight().toNullable()?.sortOrder, 1);
    expect(adapter.requests.last.path, '/v1/levels/1');

    final module = await service.getModule('2');
    expect(module.getRight().toNullable()?.title, 'Module Two');
    expect(adapter.requests.last.path, '/v1/modules/2');

    final lecture = await service.getLecture('3');
    expect(lecture.getRight().toNullable()?.durationSeconds, 600);
    expect(adapter.requests.last.method, 'GET');
    expect(adapter.requests.last.path, '/v1/lectures/3');
  });

  test('accepts a bare list for my levels', () async {
    final adapter = _Adapter((_) =>
        (200, '[{"id":"1","number":1,"title":"Foundations","modules":[]}]'));
    final service = _service(adapter);

    final levels = await service.getMyLevels();

    expect(levels.getRight().toNullable()?.single.id, '1');
  });

  test('downloads a resource and returns its signed URL', () async {
    final adapter = _Adapter((_) => (
          200,
          '{"data":{"url":"https://cdn.example.test/guide.pdf",'
              '"expires_at":"2026-01-01T00:00:00Z","file_name":"guide.pdf"}}'
        ));
    final service = _service(adapter);

    final result = await service.downloadResource('9');

    final download = result.getRight().toNullable();
    expect(download?.url.toString(), 'https://cdn.example.test/guide.pdf');
    expect(download?.fileName, 'guide.pdf');
    expect(adapter.requests.last.method, 'GET');
    expect(adapter.requests.last.path, '/v1/resources/9/download');
  });

  test('rejects unsafe identifiers without sending a request', () async {
    final adapter = _Adapter((_) => (200, '{"data":{}}'));
    final service = _service(adapter);

    final result = await service.getLevelDetails('../secret');

    expect(result.getLeft().toNullable(), isA<ValidationFailure>());
    expect(adapter.requests, isEmpty);
  });
}
