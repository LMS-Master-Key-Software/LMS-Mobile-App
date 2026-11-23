import 'dart:typed_data';

import 'package:cources/src/features/auth/domain/entities/user.dart';
import 'package:cources/src/features/auth/presentation/providers/change_password_cubit.dart';
import 'package:cources/src/features/auth/presentation/providers/initial_password_cubit.dart';
import 'package:cources/src/services/api/api_contract.dart';
import 'package:cources/src/services/api/api_runtime.dart';
import 'package:cources/src/services/api/auth_api_service.dart';
import 'package:cources/src/services/api/backend_api_client.dart';
import 'package:cources/src/services/auth_token_store.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'auth_test_helpers.dart';

/// The two password flows are different endpoints with different rules, and
/// the app must never confuse them:
///
///  * `POST /v1/auth/initial-password` — forced on first login, replaces the
///    admin-issued password, no token rotation in the published contract.
///  * `POST /v1/auth/change-password`  — voluntary, any time, **rotates the
///    bearer token**.
const _changePasswordResponse = '''
{
  "message": "Password changed successfully.",
  "data": {
    "token": "tok-new",
    "token_type": "Bearer",
    "password_change_required": false,
    "user": {
      "id": 1,
      "name": "Example Candidate",
      "email": "candidate@example.com",
      "phone": null,
      "status": "active",
      "password_changed_at": "2026-11-23T10:30:00.000000Z"
    }
  }
}
''';

class _Store implements AuthTokenStorage {
  _Store(this._token);
  String? _token;
  int clears = 0;

  @override
  Future<String?> read() async => _token;

  @override
  Future<void> save(String token) async => _token = token;

  @override
  Future<void> clear() async {
    clears++;
    _token = null;
  }
}

class _Adapter implements HttpClientAdapter {
  _Adapter(this.respond);
  final (int, String) Function(RequestOptions options) respond;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, body) = respond(options);
    return ResponseBody.fromString(body, status, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

AuthApiService _service(_Adapter adapter, _Store store) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api'))
    ..httpClientAdapter = adapter;
  return AuthApiService(
    client: BackendApiClient(
      dio: dio,
      runtime: ApiRuntime(
        mode: ApiRuntimeMode.real,
        baseUrl: dio.options.baseUrl,
      ),
    ),
    tokenStore: store,
  );
}

void main() {
  test('the two flows are different paths', () {
    expect(ApiContract.initialPassword, '/v1/auth/initial-password');
    expect(ApiContract.changePassword, '/v1/auth/change-password');
    expect(ApiContract.changePassword, isNot(ApiContract.initialPassword));
  });

  group('AuthApiService.changePassword', () {
    test('posts the documented body to the voluntary endpoint', () async {
      final adapter = _Adapter((_) => (200, _changePasswordResponse));
      final store = _Store('tok-old');

      final result = await _service(adapter, store).changePassword(
        currentPassword: 'Old!Password123',
        newPassword: 'New!Password123',
      );

      expect(result.isRight(), isTrue);
      final sent = adapter.requests.single;
      expect(sent.method, 'POST');
      expect(sent.path, '/v1/auth/change-password');
      expect(sent.data, {
        'current_password': 'Old!Password123',
        'password': 'New!Password123',
        'password_confirmation': 'New!Password123',
      });
    });

    test('adopts the rotated token', () async {
      final adapter = _Adapter((_) => (200, _changePasswordResponse));
      final store = _Store('tok-old');

      await _service(adapter, store).changePassword(
        currentPassword: 'old',
        newPassword: 'new',
      );

      // The server invalidates the old token. Without this the next call
      // would 401 and the candidate would be signed out mid-session.
      expect(await store.read(), 'tok-new');
    });

    test('returns the refreshed record with password_changed_at', () async {
      final adapter = _Adapter((_) => (200, _changePasswordResponse));
      final user = (await _service(adapter, _Store('tok-old')).changePassword(
        currentPassword: 'old',
        newPassword: 'new',
      ))
          .getRight()
          .toNullable();

      expect(user?.email, 'candidate@example.com');
      expect(user?.status, 'active');
      expect(user?.phone, isNull);
      expect(user?.passwordChangedAt, isNotNull);
      expect(user?.hasChangedInitialPassword, isTrue);
    });

    test('keeps the old token when the server does not rotate it', () async {
      final adapter = _Adapter((_) => (
            200,
            '{"data":{"user":{"id":1,"name":"A","email":"a@b.test",'
                '"status":"active","password_changed_at":"2026-11-23T10:30:00Z"}}}'
          ));
      final store = _Store('tok-old');

      final result = await _service(adapter, store).changePassword(
        currentPassword: 'old',
        newPassword: 'new',
      );

      expect(result.isRight(), isTrue);
      expect(await store.read(), 'tok-old');
    });

    test('a wrong current password stays a failure', () async {
      final adapter = _Adapter((_) => (
            422,
            '{"message":"The current password is incorrect.",'
                '"error":{"current_password":["The current password is incorrect."]}}'
          ));
      final store = _Store('tok-old');

      final result = await _service(adapter, store).changePassword(
        currentPassword: 'wrong',
        newPassword: 'new',
      );

      final failure = result.getLeft().toNullable();
      expect(failure, isA<ValidationFailure>());
      expect((failure! as ValidationFailure).errorFor('current_password'),
          isNotNull);
      // A refused change must not touch the stored token.
      expect(await store.read(), 'tok-old');
      expect(store.clears, 0);
    });

    test('rejects an empty submission before calling the server', () async {
      final adapter = _Adapter((_) => (200, _changePasswordResponse));

      final result = await _service(adapter, _Store('tok')).changePassword(
        currentPassword: '',
        newPassword: '',
      );

      expect(result.getLeft().toNullable(), isA<ValidationFailure>());
      expect(adapter.requests, isEmpty);
    });
  });

  group('ChangePasswordCubit', () {
    test('a mismatched confirmation never reaches the network', () async {
      final repository = FakeAuthRepository();
      final cubit = ChangePasswordCubit(repository);

      final changed = await cubit.submit(
        currentPassword: 'Old!Password123',
        newPassword: 'New!Password123',
        confirmPassword: 'Different!123',
      );

      expect(changed, isFalse);
      expect(repository.voluntaryChangeCalls, 0);
      final state = cubit.state;
      expect(state, isA<ChangePasswordFailed>());
      expect(
        (state as ChangePasswordFailed).errorFor('password_confirmation'),
        isNotNull,
      );
      await cubit.close();
    });

    test('reusing the current password is refused locally', () async {
      final repository = FakeAuthRepository();
      final cubit = ChangePasswordCubit(repository);

      final changed = await cubit.submit(
        currentPassword: 'Same!Password123',
        newPassword: 'Same!Password123',
        confirmPassword: 'Same!Password123',
      );

      expect(changed, isFalse);
      expect(repository.voluntaryChangeCalls, 0);
      expect((cubit.state as ChangePasswordFailed).errorFor('password'),
          isNotNull);
      await cubit.close();
    });

    test('a success exposes the refreshed user', () async {
      final repository = FakeAuthRepository();
      final cubit = ChangePasswordCubit(repository);

      final changed = await cubit.submit(
        currentPassword: 'Old!Password123',
        newPassword: 'New!Password123',
        confirmPassword: 'New!Password123',
      );

      expect(changed, isTrue);
      expect(repository.voluntaryChangeCalls, 1);
      expect(cubit.state, isA<ChangePasswordSucceeded>());
      expect((cubit.state as ChangePasswordSucceeded).user, isA<AppUser>());
      await cubit.close();
    });

    test('a server failure is surfaced and reports no change', () async {
      final repository = FakeAuthRepository()
        ..failure = const ServerFailure('boom');
      final cubit = ChangePasswordCubit(repository);

      final changed = await cubit.submit(
        currentPassword: 'Old!Password123',
        newPassword: 'New!Password123',
        confirmPassword: 'New!Password123',
      );

      expect(changed, isFalse);
      expect(cubit.state, isA<ChangePasswordFailed>());
      await cubit.close();
    });

    test('does not use the forced initial-password call', () async {
      // The whole point of the split: account settings must not hit the
      // first-login endpoint.
      final repository = FakeAuthRepository();
      final cubit = ChangePasswordCubit(repository);

      await cubit.submit(
        currentPassword: 'Old!Password123',
        newPassword: 'New!Password123',
        confirmPassword: 'New!Password123',
      );

      expect(repository.changePasswordCalls, 0,
          reason: 'changePasswordCalls counts the initial-password flow');
      expect(repository.voluntaryChangeCalls, 1);
      await cubit.close();
    });
  });

  group('InitialPasswordCubit still drives the forced flow', () {
    test('uses the initial-password call, not the voluntary one', () async {
      final repository = FakeAuthRepository();
      final cubit = InitialPasswordCubit(repository);

      await cubit.submit(
        currentPassword: 'Old!Password123',
        newPassword: 'New!Password123',
        confirmPassword: 'New!Password123',
      );

      expect(cubit.state, isA<InitialPasswordSucceeded>());
      expect(repository.changePasswordCalls, 1);
      expect(repository.voluntaryChangeCalls, 0);
      await cubit.close();
    });
  });
}
