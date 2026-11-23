import 'dart:typed_data';

import 'package:cources/src/features/auth/data/repositories/account_state_repository.dart';
import 'package:cources/src/services/api/api_contract.dart';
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

AccountStateRepository _repository(_Adapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
  dio.httpClientAdapter = adapter;
  return AccountStateRepository(
    client: BackendApiClient(
      dio: dio,
      runtime: const ApiRuntime(
        mode: ApiRuntimeMode.real,
        baseUrl: 'https://api.example.test',
      ),
    ),
  );
}

String _me(String status, {String? passwordChangedAt = '2026-11-01T10:00:00Z'}) =>
    '{"message":"ok","data":{"id":7,"name":"Candidate",'
    '"email":"c@example.com","phone":null,"status":"$status",'
    '"password_changed_at":${passwordChangedAt == null ? 'null' : '"$passwordChangedAt"'}}}';

/// `GET /v1/me` is the only call the app makes on every protected navigation,
/// and the only schema the API publishes in full. It is where a suspension
/// applied *after* sign-in becomes visible.
void main() {
  group('GET /v1/me drives the account gate', () {
    test('calls the documented path', () async {
      final adapter = _Adapter((_) => (200, _me('active')));
      await _repository(adapter).load();

      expect(adapter.requests.single.path, ApiContract.me);
      expect(ApiContract.me, '/v1/me');
    });

    test('an active account passes the gate', () async {
      final adapter = _Adapter((_) => (200, _me('active')));
      final flags = (await _repository(adapter).load()).getRight().toNullable();

      expect(flags, isNotNull);
      expect(flags!.isNewlyRegistered, isFalse);
      expect(flags.profileComplete, isTrue);
    });

    test('a suspended account becomes a terminal failure, not a pass',
        () async {
      final adapter = _Adapter((_) => (200, _me('suspended')));
      final failure = (await _repository(adapter).load()).getLeft().toNullable();

      // Without this the candidate keeps browsing until some unrelated call
      // happens to fail; `handleApiFailure` routes this to S-suspended.
      expect(failure, isA<AccountSuspendedFailure>());
    });

    test('an account bound to another device is terminal too', () async {
      final adapter = _Adapter((_) => (200, _me('other_device')));
      final failure = (await _repository(adapter).load()).getLeft().toNullable();

      expect(failure, isA<DeviceResetRequiredFailure>());
    });

    test('a never-changed password still forces the first-login screen',
        () async {
      final adapter =
          _Adapter((_) => (200, _me('pending', passwordChangedAt: null)));
      final flags = (await _repository(adapter).load()).getRight().toNullable();

      expect(flags!.isNewlyRegistered, isTrue);
    });
  });
}
