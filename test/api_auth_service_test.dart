import 'dart:typed_data';

import 'package:cources/src/middleware/auth_token_interceptor.dart';
import 'package:cources/src/services/api/academy_dto.dart';
import 'package:cources/src/services/api/api_runtime.dart';
import 'package:cources/src/services/api/auth_api_service.dart';
import 'package:cources/src/services/api/auth_dto.dart';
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
  int saves = 0;
  int clears = 0;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> save(String token) async {
    saves++;
    value = token;
  }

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
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, body) = respond(options);
    return ResponseBody.fromString(body, status, headers: {
      Headers.contentTypeHeader: ['application/json']
    });
  }

  @override
  void close({bool force = false}) {}
}

AuthApiService _service(_Adapter adapter, _Store store) {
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
  return AuthApiService(
    client: BackendApiClient(dio: dio, runtime: runtime),
    tokenStore: store,
  );
}

void main() {
  test('request DTOs serialize the published payload keys', () {
    expect(
      const LoginRequest(email: ' a@b.com ', password: 'secret').toJson(),
      {'email': 'a@b.com', 'password': 'secret'},
    );
    expect(
      const ChangeInitialPasswordRequest(
        currentPassword: 'old',
        password: 'new',
      ).toJson(),
      {
        'current_password': 'old',
        'password': 'new',
        'password_confirmation': 'new',
      },
    );
  });

  test('UserDto normalizes the /v1/me envelope', () {
    final user = UserDto.fromJson({
      'message': 'ok',
      'data': {
        'id': 7,
        'name': ' Student ',
        'email': 'student@example.com',
        'phone': null,
        'status': 'active',
        'password_changed_at': null,
      },
    });

    expect(user.id, '7');
    expect(user.name, 'Student');
    expect(user.phone, isNull);
    expect(user.status, 'active');
    expect(user.hasChangedInitialPassword, isFalse);
    expect(user.toJson()['password_changed_at'], isNull);
  });

  test('UserDto rejects a response that breaks the contract', () {
    expect(
      () => UserDto.fromJson({
        'id': 7,
        'name': 'Student',
        'email': 'student@example.com',
        'phone': null,
        'password_changed_at': null,
      }),
      throwsA(isA<ServerFailure>()),
    );
  });

  test('login stores the bearer token and returns the session user', () async {
    final store = _Store();
    final adapter = _Adapter((_) => (
          200,
          '{"message":"ok","data":{"token":"tok-1","user":{"id":7,"email":"student@example.com","name":"Student","status":"active","password_changed_at":null}}}'
        ));
    final service = _service(adapter, store);

    final result = await service.login(
      email: ' student@example.com ',
      password: 'secret',
    );
    final session = result.getRight().toNullable();

    expect(session?.token, 'tok-1');
    expect(session?.profile?.id, '7');
    expect(store.value, 'tok-1');
    expect(store.saves, 1);
    expect(adapter.requests.single.method, 'POST');
    expect(adapter.requests.single.path, '/v1/auth/login');
    expect(adapter.requests.single.data, {
      'email': 'student@example.com',
      'password': 'secret',
    });
    expect(adapter.requests.single.headers['X-Installation-Secret'],
        _InstallationSecret.secret);
  });

  test('login maps a 422 validation bag to field errors', () async {
    final store = _Store();
    final adapter = _Adapter((_) => (
          422,
          '{"message":"The given data was invalid.","errors":{"password":["The password field is required."]}}'
        ));
    final service = _service(adapter, store);

    final failure = (await service.login(email: 'a@b.com', password: 'x'))
        .getLeft()
        .toNullable();

    expect(failure, isA<ValidationFailure>());
    expect(
      (failure! as ValidationFailure).errorFor('password'),
      'The password field is required.',
    );
    expect(store.saves, 0);
  });

  test('empty credentials fail before any request', () async {
    final adapter = _Adapter((_) => (200, '{}'));
    final service = _service(adapter, _Store());

    final failure =
        (await service.login(email: ' ', password: '')).getLeft().toNullable();

    expect(failure, isA<ValidationFailure>());
    expect(adapter.requests, isEmpty);
  });

  test('initial password uses the published endpoint and payload', () async {
    final store = _Store('tok-3');
    final adapter = _Adapter((_) => (200, '{"message":"ok","data":{}}'));
    final service = _service(adapter, store);

    final result = await service.changeInitialPassword(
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

  test('logout clears the local token even when the server rejects it',
      () async {
    final store = _Store('tok-4');
    final adapter = _Adapter((_) => (401, '{"message":"Unauthenticated."}'));
    final service = _service(adapter, store);

    final result = await service.logout();

    expect(result.isRight(), isTrue);
    expect(store.value, isNull);
    expect(store.clears, greaterThanOrEqualTo(1));
    expect(adapter.requests.single.path, '/v1/auth/logout');
  });

  test('resource download requires an absolute HTTPS URL', () {
    final resource = ResourceDownloadDto.fromJson({
      'data': {
        'url': 'https://cdn.example.com/secure/notes.pdf?token=1',
        'expires_at': '2026-11-06T10:05:00Z',
        'file_name': 'notes.pdf',
        'mime_type': 'application/pdf',
      },
    });

    expect(resource.url.host, 'cdn.example.com');
    expect(resource.fileName, 'notes.pdf');
    expect(resource.mimeType, 'application/pdf');
    expect(resource.expiresAt, isNotNull);
    expect(
      () => ResourceDownloadDto.fromJson({
        'data': {'url': 'http://cdn.example.com/notes.pdf'},
      }),
      throwsA(isA<ServerFailure>()),
    );
  });

  test('missing API_BASE_URL falls back to production but empty stays closed',
      () {
    final fallback = ApiRuntime.fromEnvironment(
      values: const {},
      debugBuild: false,
    );
    expect(fallback.baseUrl, ApiDefaults.baseUrl);
    expect(fallback.isConfigured, isTrue);

    final empty = ApiRuntime.fromEnvironment(
      values: const {'API_MODE': 'real', 'API_BASE_URL': ''},
      debugBuild: false,
    );
    expect(empty.baseUrl, isEmpty);
    expect(empty.isConfigured, isFalse);
  });
}
