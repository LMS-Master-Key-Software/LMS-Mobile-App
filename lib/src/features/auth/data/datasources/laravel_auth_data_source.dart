import 'dart:async';

import 'package:fpdart/fpdart.dart' show left, right;

import 'package:cources/src/config/app_config.dart';
import 'package:cources/src/services/api/api_contract.dart';
import 'package:cources/src/services/api/api_runtime.dart';
import 'package:cources/src/services/api/auth_api_service.dart';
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
    AuthApiService? authService,
  })  : _client = client ?? BackendApiClient(),
        _tokenStore = tokenStore ?? AuthTokenStore.instance,
        _injectedRuntime = runtime,
        _authService = authService;

  final BackendApiClient _client;
  final AuthTokenStorage _tokenStore;
  final ApiRuntime? _injectedRuntime;
  AuthApiService? _authService;

  AuthApiService get _auth =>
      _authService ??= AuthApiService(client: _client, tokenStore: _tokenStore);

  ApiRuntime get _runtime => _injectedRuntime ?? AppConfig.apiRuntime;

  final StreamController<Map<String, dynamic>?> _authStateController =
      StreamController<Map<String, dynamic>?>.broadcast();

  static const _unsupported = FeatureNotSupportedFailure(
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
    final result = await _auth.login(email: email, password: password);
    return result.map((session) {
      // Normalise the transport flags onto the user record so the repository
      // can build an `AuthSession` without re-parsing an envelope.
      final user = <String, dynamic>{
        ...session.user,
        'status': session.status.name,
        'password_change_required': session.requiresPasswordChange,
      };
      _authStateController.add(user);
      return user;
    });
  }

  @override
  FutureEither<void> logout() async {
    try {
      return await _auth.logout();
    } finally {
      _authStateController.add(null);
    }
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
  FutureEither<void> changeInitialPassword({
    required String currentPassword,
    required String newPassword,
  }) =>
      _auth.changeInitialPassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

  @override
  FutureEither<Map<String, dynamic>?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final result = await _auth.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    return result.map((user) {
      final record = user.toJson();
      // Keep the session in step: the record carries the new
      // `password_changed_at`, which is what the account gate reads.
      _authStateController.add(Map<String, dynamic>.from(record));
      return Map<String, dynamic>.from(record);
    });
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

  Future<void> dispose() async {
    await _authStateController.close();
  }
}
