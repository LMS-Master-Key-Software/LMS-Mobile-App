import 'package:fpdart/fpdart.dart' show left, right;

import '../../utils/failure.dart';
import '../../utils/typedefs.dart';
import 'api_contract.dart';
import 'auth_dto.dart';
import 'backend_api_client.dart';
import '../auth_token_store.dart';

class AuthApiService {
  AuthApiService({
    BackendApiClient? client,
    AuthTokenStorage? tokenStore,
  })  : _client = client ?? BackendApiClient(),
        _tokenStore = tokenStore ?? AuthTokenStore.instance;

  final BackendApiClient _client;
  final AuthTokenStorage _tokenStore;

  FutureEither<AuthSessionDto> login({
    required String email,
    required String password,
  }) async {
    final request = LoginRequest(email: email, password: password);
    if (!request.isValid) {
      return left(
        const ValidationFailure('Enter your email address and password.'),
      );
    }

    final result = await _client.request<Object?>(
      'POST',
      ApiContract.login,
      data: request.toJson(),
      decode: (body) => body,
    );
    final failure = result.getLeft().toNullable();
    if (failure != null) return left(failure);

    final body = result.getRight().toNullable();
    final token = _extractToken(body);
    if (token == null) {
      return left(
        const ServerFailure(
          'Login succeeded but the backend did not return an access token.',
        ),
      );
    }

    final user = _extractUser(body);
    if (user == null) {
      return left(
        const ServerFailure(
          'Login succeeded but the backend did not return a user record.',
        ),
      );
    }

    final status = AuthSessionDto.readStatus(body, user);
    final requiresPasswordChange =
        AuthSessionDto.readPasswordChangeRequired(body, user);

    // Terminal states: never keep a token the candidate cannot use. The
    // failures below carry a dedicated destination (see `handleApiFailure`).
    if (status.isTerminal) {
      await _tokenStore.clear();
      final message = _statusMessage(body);
      return left(switch (status) {
        AccountStatus.suspended => AccountSuspendedFailure(
            message ??
                'Your account has been suspended. Contact support for help.',
          ),
        _ => DeviceResetRequiredFailure(
            message ?? 'This account is already active on another device.',
          ),
      });
    }

    // A pending account keeps its short-lived token: it is the credential for
    // `POST /v1/auth/initial-password` and for nothing else.
    await _tokenStore.save(token);
    return right(AuthSessionDto(
      token: token,
      user: user,
      status: status,
      requiresPasswordChange: requiresPasswordChange,
    ));
  }

  static String? _statusMessage(Object? body) {
    final root = _map(body);
    final value = root?['message'] ?? _map(root?['data'])?['message'];
    if (value is! String) return null;
    final message = value.trim();
    return message.isEmpty ? null : message;
  }

  FutureEitherVoid logout() async {
    await _client.request<Object?>(
      'POST',
      ApiContract.logout,
      decode: (body) => body,
    );
    await _tokenStore.clear();
    return right(null);
  }

  /// `POST /v1/auth/change-password` — a voluntary change by the candidate.
  ///
  /// Separate from [changeInitialPassword]: that one is the forced first-login
  /// replacement of the admin-issued password. This one is reached from
  /// account settings at any time.
  ///
  /// The response rotates the bearer token. Adopting it is not optional: the
  /// server invalidates the old one, so skipping this would sign the candidate
  /// out on their very next request. The refreshed user record is returned so
  /// the caller can update `password_changed_at` without re-reading `/v1/me`.
  FutureEither<UserDto> changePassword({
    required String currentPassword,
    required String newPassword,
    String? confirmPassword,
  }) async {
    final request = ChangeInitialPasswordRequest(
      currentPassword: currentPassword,
      password: newPassword,
      passwordConfirmation: confirmPassword,
    );
    if (!request.isValid) {
      return left(
          const ValidationFailure('Enter the current and new password.'));
    }

    final result = await _client.request<Object?>(
      'POST',
      ApiContract.changePassword,
      data: request.toJson(),
      decode: (body) => body,
    );
    final failure = result.getLeft().toNullable();
    if (failure != null) return left(failure);

    final body = result.getRight().toNullable();
    final rotated = _extractToken(body);
    if (rotated != null) await _tokenStore.save(rotated);

    final user = _extractUser(body);
    if (user == null) {
      // The password did change — the request succeeded — so this is not
      // reported as a failed change. The caller refreshes from `/v1/me`.
      return left(const ServerFailure(
        'Password changed, but the backend did not return the user record.',
      ));
    }
    try {
      return right(UserDto.fromJson(user));
    } on Failure catch (invalid) {
      return left(invalid);
    }
  }

  FutureEitherVoid changeInitialPassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final request = ChangeInitialPasswordRequest(
      currentPassword: currentPassword,
      password: newPassword,
    );
    if (!request.isValid) {
      return left(
          const ValidationFailure('Enter the current and new password.'));
    }

    final result = await _client.request<Object?>(
      'POST',
      ApiContract.initialPassword,
      data: request.toJson(),
      decode: (body) => body,
    );
    final failure = result.getLeft().toNullable();
    if (failure != null) return left(failure);

    // The published contract answers `MessageOnly`, but if the backend
    // rotates the short-lived token for a full one, adopt it immediately so
    // the next request is already authorised. Otherwise the existing token
    // stays valid once `password_changed_at` is set.
    final rotated = _extractToken(result.getRight().toNullable());
    if (rotated != null) await _tokenStore.save(rotated);
    return right(null);
  }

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
}
