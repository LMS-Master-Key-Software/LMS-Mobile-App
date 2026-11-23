import 'dart:typed_data';

import 'package:cources/src/features/auth/data/datasources/laravel_auth_data_source.dart';
import 'package:cources/src/middleware/auth_token_interceptor.dart';
import 'package:cources/src/services/api/api_runtime.dart';
import 'package:cources/src/services/api/backend_api_client.dart';
import 'package:cources/src/services/api_token_provider.dart';
import 'package:cources/src/services/auth_token_store.dart';
import 'package:cources/src/services/device_identity_service.dart';
import 'package:cources/src/services/installation_secret_service.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _Store implements AuthTokenStorage {
  _Store([this.value]);

  String? value;
  int clears = 0;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> save(String token) async => value = token;

  @override
  Future<void> clear() async {
    clears++;
    value = null;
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
      '00112233445566778899aabbccddeeff00112233445566778899aabbccddeeff';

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

LaravelAuthDataSource _source(_Adapter adapter, _Store store) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
  dio.httpClientAdapter = adapter;
  dio.interceptors.add(AuthTokenInterceptor(
    tokenProvider: StoredBearerTokenProvider(store),
    deviceIdentity: _Device(),
    installationSecret: _InstallationSecret(),
  ));
  const runtime = ApiRuntime(
    mode: ApiRuntimeMode.real,
    baseUrl: 'https://api.example.test',
  );
  return LaravelAuthDataSource(
    client: BackendApiClient(dio: dio, runtime: runtime),
    tokenStore: store,
    runtime: runtime,
  );
}

void main() {
  test('login stores the token and returns the user envelope', () async {
    final store = _Store();
    final adapter = _Adapter((_) => (
          200,
          '{"message":"ok","data":{"token":"tok-1","user":{"id":7,"email":"student@example.com","name":"Student","status":"active","password_changed_at":null}}}'
        ));
    final source = _source(adapter, store);

    final result = await source.login(
      email: ' student@example.com ',
      password: 'secret',
    );
    final user = result.getRight().toNullable();

    expect(user?['id'], 7);
    expect(store.value, 'tok-1');
    expect(adapter.requests.single.method, 'POST');
    expect(adapter.requests.single.path, '/v1/auth/login');
    expect(adapter.requests.single.data, {
      'email': 'student@example.com',
      'password': 'secret',
    });
    expect(adapter.requests.single.headers['X-Installation-Secret'],
        _InstallationSecret.secret);
  });

  test('session check uses /v1/me with the stored bearer token', () async {
    final store = _Store('tok-2');
    final adapter = _Adapter((_) => (
          200,
          '{"message":"ok","data":{"id":7,"name":"Student","email":"student@example.com","phone":null,"status":"active","password_changed_at":null}}'
        ));
    final source = _source(adapter, store);

    final result = await source.getCurrentUser();
    final user = result.getRight().toNullable();

    expect(user?['email'], 'student@example.com');
    expect(adapter.requests.single.path, '/v1/me');
    expect(
      adapter.requests.single.headers['Authorization'],
      'Bearer tok-2',
    );
  });

  test('initial password uses the published endpoint and payload', () async {
    final store = _Store('tok-3');
    final adapter = _Adapter((_) => (200, '{"message":"ok","data":{}}'));
    final source = _source(adapter, store);

    final result = await source.changeInitialPassword(
      currentPassword: 'old',
      newPassword: 'new-secret',
    );

    expect(result.isRight(), isTrue);
    expect(adapter.requests.single.method, 'POST');
    expect(adapter.requests.single.path, '/v1/auth/initial-password');
    expect(adapter.requests.single.data, {
      'current_password': 'old',
      'password': 'new-secret',
      'password_confirmation': 'new-secret',
    });
  });

  test('a voluntary change uses its own endpoint and adopts the new token',
      () async {
    final store = _Store('tok-old');
    final adapter = _Adapter((_) => (
          200,
          '{"message":"Password changed successfully.","data":{'
              '"token":"tok-new","token_type":"Bearer",'
              '"password_change_required":false,'
              '"user":{"id":1,"name":"Example Candidate",'
              '"email":"candidate@example.com","phone":null,'
              '"status":"active",'
              '"password_changed_at":"2026-11-23T10:30:00.000000Z"}}}'
        ));
    final source = _source(adapter, store);

    final result = await source.changePassword(
      currentPassword: 'old',
      newPassword: 'new-secret',
    );

    expect(result.isRight(), isTrue);
    // A different route from the forced first-login one.
    expect(adapter.requests.single.path, '/v1/auth/change-password');
    expect(adapter.requests.single.method, 'POST');
    expect(adapter.requests.single.data, {
      'current_password': 'old',
      'password': 'new-secret',
      'password_confirmation': 'new-secret',
    });
    // The server invalidates the old token, so the rotated one must be stored
    // or the very next request would sign the candidate out.
    expect(await store.read(), 'tok-new');
    final user = result.getRight().toNullable();
    expect(user?['email'], 'candidate@example.com');
    expect(user?['password_changed_at'], isNotNull);
  });

  test('logout clears the local token even when the server rejects it',
      () async {
    final store = _Store('tok-4');
    final adapter = _Adapter((_) => (401, '{"message":"Unauthenticated."}'));
    final source = _source(adapter, store);

    final result = await source.logout();

    expect(result.isRight(), isTrue);
    expect(store.value, isNull);
    expect(store.clears, greaterThanOrEqualTo(1));
    expect(adapter.requests.single.path, '/v1/auth/logout');
  });

  test('unsupported account features fail explicitly without a request',
      () async {
    final store = _Store();
    final adapter = _Adapter((_) => (200, '{}'));
    final source = _source(adapter, store);

    final result = await source.forgotPassword(email: 'student@example.com');

    expect(result.getLeft().toNullable(), isA<FeatureNotSupportedFailure>());
    expect(adapter.requests, isEmpty);
  });
}
