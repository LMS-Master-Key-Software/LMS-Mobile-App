import 'dart:typed_data';

import 'package:cources/src/middleware/auth_token_interceptor.dart';
import 'package:cources/src/services/auth_token_store.dart';
import 'package:cources/src/services/device_identity_service.dart';
import 'package:cources/src/services/installation_secret_service.dart';
import 'package:cources/src/services/session_expiry_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeTokenStore implements AuthTokenStore {
  _FakeTokenStore(this.token);

  String? token;
  int clearCalls = 0;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> save(String value) async {
    token = value;
  }

  @override
  Future<void> clear() async {
    clearCalls++;
    token = null;
  }
}

class _FakeDeviceIdentity implements DeviceIdentityService {
  @override
  Future<String?> getInstallId() async => 'install-1';

  @override
  String get platform => 'test';
}

class _FakeInstallationSecret implements InstallationSecretService {
  static const secret =
      '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';

  @override
  Future<String> getSecret() async => secret;
}

class _UnauthorizedAdapter implements HttpClientAdapter {
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    return ResponseBody.fromString(
      '{"message":"Unauthenticated."}',
      401,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _dioWith(_UnauthorizedAdapter adapter, _FakeTokenStore tokenStore) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
  dio.httpClientAdapter = adapter;
  dio.interceptors.add(
    AuthTokenInterceptor(
      tokenStore: tokenStore,
      deviceIdentity: _FakeDeviceIdentity(),
      installationSecret: _FakeInstallationSecret(),
    ),
  );
  return dio;
}

void main() {
  test('401 on a token request clears the token and expires the session',
      () async {
    final tokenStore = _FakeTokenStore('stored-token');
    final adapter = _UnauthorizedAdapter();
    final dio = _dioWith(adapter, tokenStore);
    final expired = SessionExpiryService.instance.expired.first;

    await expectLater(dio.get<void>('/profile'), throwsA(isA<DioException>()));
    await expired;

    expect(
        adapter.lastRequest?.headers['Authorization'], 'Bearer stored-token');
    expect(adapter.lastRequest?.headers['X-Installation-Secret'],
        _FakeInstallationSecret.secret);
    expect(tokenStore.clearCalls, 1);
    expect(tokenStore.token, isNull);
  });

  test('401 without a token does not expire a shared session', () async {
    final tokenStore = _FakeTokenStore(null);
    final adapter = _UnauthorizedAdapter();
    final dio = _dioWith(adapter, tokenStore);
    var expired = false;
    final subscription = SessionExpiryService.instance.expired.listen((_) {
      expired = true;
    });
    addTearDown(subscription.cancel);

    await expectLater(
        dio.post<void>('/auth/login'), throwsA(isA<DioException>()));
    await Future<void>.delayed(Duration.zero);

    expect(tokenStore.clearCalls, 0);
    expect(expired, isFalse);
  });

  test('credentials are not attached to an untrusted absolute URL', () async {
    final tokenStore = _FakeTokenStore('stored-token');
    final adapter = _UnauthorizedAdapter();
    final dio = _dioWith(adapter, tokenStore);
    var expired = false;
    final subscription = SessionExpiryService.instance.expired.listen((_) {
      expired = true;
    });
    addTearDown(subscription.cancel);

    await expectLater(
      dio.get<void>('https://outside.example.test/private'),
      throwsA(isA<DioException>()),
    );
    await Future<void>.delayed(Duration.zero);

    expect(adapter.lastRequest?.headers['Authorization'], isNull);
    expect(adapter.lastRequest?.headers['X-Device-Id'], isNull);
    expect(adapter.lastRequest?.headers['X-Installation-Secret'], isNull);
    expect(tokenStore.clearCalls, 0);
    expect(expired, isFalse);
  });
}
