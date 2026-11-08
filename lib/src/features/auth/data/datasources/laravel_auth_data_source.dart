import 'dart:async';

import 'package:fpdart/fpdart.dart' show left, right;

import 'package:cources/src/config/app_config.dart';
import 'package:cources/src/services/api/api_contract.dart';
import 'package:cources/src/services/api/api_runtime.dart';
import 'package:cources/src/services/api/backend_api_client.dart';
import 'package:cources/src/services/auth_token_store.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:cources/src/utils/typedefs.dart';

import 'auth_remote_data_source.dart';

/// Auth contract implemented against the Master Key Academy Laravel API.
///
/// Only endpoints present in the published OpenAPI document are called.
/// Unsupported account features fail explicitly instead of hitting 404s.
class LaravelAuthDataSource implements AuthRemoteDataSource {
  LaravelAuthDataSource({
    BackendApiClient? client,
    AuthTokenStorage? tokenStore,
    ApiRuntime? runtime,
  })  : _client = client ?? BackendApiClient(),
        _tokenStore = tokenStore ?? AuthTokenStore.instance,
        _injectedRuntime = runtime;

  final BackendApiClient _client;
  final AuthTokenStorage _tokenStore;
  final ApiRuntime? _injectedRuntime;

  ApiRuntime get _runtime => _injectedRuntime ?? AppConfig.apiRuntime;

  final StreamController<Map<String, dynamic>?> _authStateController =
      StreamController<Map<String, dynamic>?>.broadcast();

  static const _unsupported = BackendUnavailableFailure(
    'This account feature is not available on the connected backend yet.',
  );

  @override
  Stream<Map<String, dynamic>?> get authStateChanges =>
      _authStateController.stream;

  @override
  FutureEither<Map<String, dynamic>?> login({
    required String email,
    required String password,
  }) async {
    final result = await _client.request<Object?>(
      'POST',
      ApiContract.login,
      data: {'email': email.trim(), 'password': password},
      decode: (body) => body,
    );
    final failure = result.getLeft().toNullable();
    if (failure != null) return left(failure);

    final body = result.getRight().toNullable();
    final token = _extractToken(body);
    if (token == null) {
      return left(const ServerFailure(
        'Login succeeded but the backend did not return an access token.',
      ));
    }

    final user = _extractUser(body);
    if (user == null) {
      return left(const ServerFailure(
        'Login succeeded but the backend did not return a user record.',
      ));
    }

    await _tokenStore.save(token);
    _authStateController.add(user);
    return right(user);
  }

  @override
  FutureEither<void> logout() async {
    try {
      await _client.request<Object?>(
        'POST',
        ApiContract.logout,
        decode: (body) => body,
      );
    } finally {
      await _tokenStore.clear();
      _authStateController.add(null);
    }
    return right(null);
  }

  @override
  FutureEither<Map<String, dynamic>?> getCurrentUser() async {
    // Without a configured API there is no session to restore. Returning
    // early also keeps secure storage out of environments that have no
    // platform implementation (widget tests).
    if (!_runtime.isConfigured) return right(null);
    final token = await _tokenStore.read();
    if (token == null) return right(null);

    final result = await _client.request<Object?>(
      'GET',
      ApiContract.me,
      decode: (body) => body,
    );
    final failure = result.getLeft().toNullable();
    if (failure != null) {
      if (failure is UnauthorizedFailure || failure is ForbiddenFailure) {
        await _tokenStore.clear();
        _authStateController.add(null);
      }
      return left(failure);
    }
    return right(_extractUser(result.getRight().toNullable()));
  }

  @override
  FutureEither<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final result = await _client.request<Object?>(
      'POST',
      ApiContract.initialPassword,
      data: {
        'current_password': currentPassword,
        'password': newPassword,
        'password_confirmation': newPassword,
      },
      decode: (body) => body,
    );
    return result.map((_) {});
  }

  @override
  FutureEither<void> forgotPassword({required String email}) async =>
      left(_unsupported);

  @override
  FutureEither<void> resendVerificationEmail({required String email}) async =>
      left(_unsupported);

  @override
  FutureEither<void> resetPassword({
    required String email,
    required String token,
    required String password,
  }) async =>
      left(_unsupported);

  @override
  FutureEither<Map<String, dynamic>?> signUp({
    required String name,
    required String email,
    required String password,
  }) async =>
      left(_unsupported);

  @override
  FutureEither<Map<String, dynamic>?> updateProfile({
    required String name,
  }) async =>
      left(_unsupported);

  @override
  FutureEither<Map<String, dynamic>?> verifyEmail({
    required String email,
    String? code,
    String? token,
  }) async =>
      left(_unsupported);

  static Map<String, dynamic>? _map(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  static Map<String, dynamic>? _extractUser(Object? body) {
    final root = _map(body);
    if (root == null) return null;

    final data = _map(root['data']);
    final user = _map(root['user']) ?? _map(data?['user']);
    if (user != null) return user;
    if (data != null && _looksLikeUser(data)) return data;
    if (_looksLikeUser(root)) return root;
    return null;
  }

  static bool _looksLikeUser(Map<String, dynamic> value) =>
      value.containsKey('id') || value.containsKey('email');

  static String? _extractToken(Object? body) {
    final root = _map(body);
    if (root == null) return null;

    final data = _map(root['data']);
    final auth = _map(root['auth']) ?? _map(data?['auth']);
    final authorization = _map(root['authorisation']) ??
        _map(data?['authorisation']) ??
        _map(auth?['authorisation']);

    for (final container in [
      root,
      data,
      auth,
      authorization,
      _map(data?['token_data']),
    ]) {
      if (container == null) continue;
      for (final key in const [
        'token',
        'access_token',
        'auth_token',
        'api_token',
        'plain_text_token',
      ]) {
        final value = container[key];
        if (value is String && value.trim().isNotEmpty) {
          return value.trim();
        }
      }
    }
    return null;
  }

  Future<void> dispose() async {
    await _authStateController.close();
  }
}
