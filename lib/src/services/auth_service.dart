import 'dart:async';

import '../config/app_config.dart';
import '../utils/utils.dart';
import 'auth_token_store.dart';
import 'package:dio/dio.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  Dio get _dio => AppConfig.dio;

  final StreamController<Map<String, dynamic>?> _authStateController =
      StreamController<Map<String, dynamic>?>.broadcast();

  Stream<Map<String, dynamic>?> get authStateChanges {
    return logAuthStateChanges(
      _authStateController.stream,
      userIdOf: (user) => user['id'] as String? ?? '',
    );
  }

  FutureEither<Map<String, dynamic>?> login({
    required String email,
    required String password,
  }) async {
    await AuthTokenStore.instance.clear();
    return runTask(
      () async {
        final response = await _dio.post<Map<String, dynamic>>(
          '/auth/login',
          data: {'email': email.trim(), 'password': password},
        );
        final data = _map(response.data);
        await _persistToken(data);
        final user = _normaliseUser(data);
        _authStateController.add(user);
        return user;
      },
      operation: 'auth.login',
      category: LogCategory.auth,
      context: {'method': 'email'},
      requiresNetwork: true,
    );
  }

  FutureEither<Map<String, dynamic>?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await AuthTokenStore.instance.clear();
    return runTask(
      () async {
        final response = await _dio.post<Map<String, dynamic>>(
          '/auth/signup',
          data: {
            'name': name.trim(),
            'email': email.trim(),
            'password': password,
            'device_name': 'mobile',
          },
        );
        final data = _map(response.data);
        await _persistToken(data);
        final user = _markEmailVerified(_normaliseUser(data), verified: false);
        _authStateController.add(user);
        return user;
      },
      operation: 'auth.signUp',
      category: LogCategory.auth,
      context: {'method': 'email'},
      requiresNetwork: true,
    );
  }

  FutureEither<void> resendVerificationEmail({required String email}) async {
    return runTask(
      () async {
        await _dio.post<void>(
          '/auth/email/verification-notification',
          data: {'email': email.trim()},
        );
      },
      operation: 'auth.resendVerificationEmail',
      category: LogCategory.auth,
      context: {'method': 'email'},
      requiresNetwork: true,
    );
  }

  FutureEither<Map<String, dynamic>?> verifyEmail({
    required String email,
    String? code,
    String? token,
  }) async {
    return runTask(
      () async {
        final response = await _dio.post<Map<String, dynamic>>(
          '/auth/email/verify',
          data: {
            'email': email.trim(),
            if (code != null && code.trim().isNotEmpty) 'code': code.trim(),
            if (token != null && token.trim().isNotEmpty) 'token': token.trim(),
          },
        );
        final data = _map(response.data);
        await _persistToken(data);
        final user = _markEmailVerified(_normaliseUser(data), verified: true);
        if (user != null) _authStateController.add(user);
        return user;
      },
      operation: 'auth.verifyEmail',
      category: LogCategory.auth,
      context: {'method': 'email'},
      requiresNetwork: true,
    );
  }

  FutureEither<void> forgotPassword({required String email}) async {
    return runTask(
      () async {
        await _dio.post<void>(
          '/auth/forgot-password',
          data: {'email': email.trim()},
        );
      },
      operation: 'auth.forgotPassword',
      category: LogCategory.auth,
      requiresNetwork: true,
    );
  }

  FutureEither<void> resetPassword({
    required String email,
    required String token,
    required String password,
  }) async {
    return runTask(
      () async {
        await _dio.post<void>(
          '/auth/password/reset',
          data: {
            'email': email.trim(),
            'token': token.trim(),
            'password': password,
            'password_confirmation': password,
          },
        );
      },
      operation: 'auth.resetPassword',
      category: LogCategory.auth,
      requiresNetwork: true,
    );
  }

  FutureEither<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    return runTask(
      () async {
        await _dio.post<void>(
          '/auth/password',
          data: {
            'current_password': currentPassword,
            'password': newPassword,
            'password_confirmation': newPassword,
          },
        );
      },
      operation: 'auth.changePassword',
      category: LogCategory.auth,
      requiresNetwork: true,
    );
  }

  FutureEither<Map<String, dynamic>?> updateProfile({
    required String name,
  }) async {
    return runTask(
      () async {
        final response = await _dio.patch<Map<String, dynamic>>(
          '/auth/profile',
          data: {'name': name.trim()},
        );
        final data = _map(response.data);
        final user = _normaliseUser(data);
        if (user != null) _authStateController.add(user);
        return user;
      },
      operation: 'auth.updateProfile',
      category: LogCategory.auth,
      requiresNetwork: true,
    );
  }

  FutureEither<void> logout() async {
    return runTask(
      () async {
        try {
          await _dio.post<void>('/auth/logout');
        } catch (error) {
          // Local sign-out must still succeed if the server is unreachable.
          AppLogger.warning(
            'Server sign-out failed; clearing the local session',
            category: LogCategory.auth,
            context: {'reason': AppErrorHandler.format(error)},
          );
        } finally {
          await AuthTokenStore.instance.clear();
          _authStateController.add(null);
        }
      },
      operation: 'auth.logout',
      category: LogCategory.auth,
      requiresNetwork: false,
    );
  }

  FutureEither<Map<String, dynamic>?> getCurrentUser() async {
    return runTask(
      () async {
        final token = await AuthTokenStore.instance.read();
        if (token == null) return null;
        try {
          final response = await _dio.get<Map<String, dynamic>>('/auth/me');
          return _normaliseUser(_map(response.data));
        } on DioException catch (error) {
          if (error.response?.statusCode == 401 ||
              error.response?.statusCode == 403) {
            await AuthTokenStore.instance.clear();
          }
          rethrow;
        }
      },
      operation: 'auth.getCurrentUser',
      category: LogCategory.auth,
    );
  }

  Future<void> _persistToken(Map<String, dynamic>? data) async {
    final token = _extractToken(data);
    if (token != null) await AuthTokenStore.instance.save(token);
  }

  static Map<String, dynamic>? _map(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  static String? _extractToken(Map<String, dynamic>? data) {
    if (data == null) return null;
    final containers = <Map<String, dynamic>>[
      data,
      if (_map(data['data']) case final nested?) nested,
      if (_map(data['auth']) case final nested?) nested,
    ];
    for (final container in containers) {
      for (final key in const [
        'token',
        'access_token',
        'auth_token',
        'api_token',
      ]) {
        final value = container[key];
        if (value is String && value.trim().isNotEmpty) return value.trim();
      }
    }
    return null;
  }

  static Map<String, dynamic>? _markEmailVerified(
    Map<String, dynamic>? user, {
    required bool verified,
  }) {
    if (user == null) return null;
    final marked = Map<String, dynamic>.from(user);
    marked.remove('email_verified_at');
    marked['email_verified'] = verified;
    marked['emailVerified'] = verified;
    return marked;
  }

  static Map<String, dynamic>? _normaliseUser(Map<String, dynamic>? data) {
    if (data == null) return null;
    final nestedData = _map(data['data']);
    final nestedUser = _map(data['user']) ??
        (nestedData == null ? null : _map(nestedData['user']));
    if (nestedUser != null) return nestedUser;
    if (nestedData != null &&
        (nestedData.containsKey('id') || nestedData.containsKey('email'))) {
      return nestedData;
    }
    return data;
  }

  void dispose() {
    _authStateController.close();
  }
}
