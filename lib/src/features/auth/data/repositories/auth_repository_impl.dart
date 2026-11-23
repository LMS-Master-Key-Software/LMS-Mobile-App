import 'package:cources/src/imports/core_imports.dart';
import 'package:cources/src/imports/packages_imports.dart';

import 'package:cources/src/features/auth/domain/entities/auth_session.dart';
import 'package:cources/src/features/auth/domain/entities/user.dart';
import 'package:cources/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:cources/src/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:cources/src/features/auth/data/datasources/laravel_auth_data_source.dart';
import 'package:cources/src/features/auth/data/models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  /// Sign-in is Laravel only; Firebase Auth is no longer part of the app.
  AuthRepositoryImpl({AuthRemoteDataSource? remoteDataSource})
      : _remoteDataSource = remoteDataSource ?? LaravelAuthDataSource();

  final AuthRemoteDataSource _remoteDataSource;

  AppUser _toUser(
    Map<String, dynamic> userData, {
    String? fallbackEmail,
    String? fallbackName,
    bool? emailVerified,
  }) {
    final model = UserModel.fromJson(userData);
    final entity = model.toEntity();
    if (fallbackEmail == null &&
        fallbackName == null &&
        emailVerified == null) {
      return entity;
    }
    return AppUser(
      id: entity.id,
      email: entity.email.isEmpty ? (fallbackEmail ?? '') : entity.email,
      name: entity.name ?? fallbackName,
      photoUrl: entity.photoUrl,
      emailVerified: emailVerified ?? entity.emailVerified,
    );
  }

  AppUser? _userOrNull(Map<String, dynamic>? data,
      {String? fallbackEmail, String? fallbackName, bool? emailVerified}) {
    if (data == null) return null;
    final user = _toUser(
      data,
      fallbackEmail: fallbackEmail,
      fallbackName: fallbackName,
      emailVerified: emailVerified,
    );
    return user.isEmpty ? null : user;
  }

  AppUser _verifiedFallback(AppUser user, String email) {
    if (user.emailVerified == false) return user;
    return AppUser(
      id: user.id,
      email: user.email.isEmpty ? email : user.email,
      name: user.name,
      photoUrl: user.photoUrl,
      emailVerified: true,
    );
  }

  @override
  Stream<AppUser?> get onAuthStateChanged {
    return _remoteDataSource.authStateChanges.map((userData) {
      if (userData == null) return null;
      return _userOrNull(userData);
    });
  }

  @override
  FutureEither<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final result =
        await _remoteDataSource.login(email: email, password: password);

    return result.flatMap((userData) {
      final user = _userOrNull(userData, fallbackEmail: email);
      if (user == null) {
        return left(const ServerFailure('Login failed: User record not found'));
      }
      return right(AuthSession(
        user: user,
        // The datasource normalises this flag onto the user record so the
        // domain never has to parse a transport envelope.
        requiresPasswordChange: _flag(userData, 'password_change_required'),
      ));
    });
  }

  static bool _flag(Map<String, dynamic>? data, String key) {
    final value = data?[key];
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final text = value.trim().toLowerCase();
      return text == 'true' || text == '1';
    }
    return false;
  }

  @override
  FutureEither<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final result = await _remoteDataSource.signUp(
      name: name,
      email: email,
      password: password,
    );

    return result.flatMap((userData) {
      final user = _userOrNull(
        userData,
        fallbackEmail: email,
        fallbackName: name,
        emailVerified: false,
      );
      if (user == null) {
        return left(
            const ServerFailure('Sign up failed: User record corrupted'));
      }
      return right(user);
    });
  }

  @override
  FutureEither<void> resendVerificationEmail({required String email}) {
    return _remoteDataSource.resendVerificationEmail(email: email);
  }

  @override
  FutureEither<AppUser> verifyEmail({
    required String email,
    String? code,
    String? token,
  }) async {
    final result = await _remoteDataSource.verifyEmail(
      email: email,
      code: code,
      token: token,
    );

    final failure = result.getLeft().toNullable();
    if (failure != null) return left(failure);

    final verifiedData = result.getRight().toNullable();
    final current = await _remoteDataSource.getCurrentUser();
    return current.fold(
      (currentFailure) {
        final verified = _userOrNull(verifiedData, fallbackEmail: email);
        return verified == null
            ? left(currentFailure)
            : right(_verifiedFallback(verified, email));
      },
      (currentData) {
        final user = _userOrNull(
          currentData ?? verifiedData,
          fallbackEmail: email,
        );
        return user == null
            ? left(
                const ServerFailure(
                  'Email verification succeeded but the session could not be refreshed',
                ),
              )
            : right(_verifiedFallback(user, email));
      },
    );
  }

  @override
  FutureEither<void> forgotPassword({required String email}) {
    return _remoteDataSource.forgotPassword(email: email);
  }

  @override
  FutureEither<void> resetPassword({
    required String email,
    required String token,
    required String password,
  }) {
    return _remoteDataSource.resetPassword(
      email: email,
      token: token,
      password: password,
    );
  }

  @override
  FutureEither<void> changeInitialPassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _remoteDataSource.changeInitialPassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  @override
  FutureEither<AppUser> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final result = await _remoteDataSource.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    return result.flatMap((userData) {
      final user = _userOrNull(userData);
      if (user == null) {
        return left(const ServerFailure(
          'Password changed but no user record was returned',
        ));
      }
      return right(user);
    });
  }

  @override
  FutureEither<AppUser> updateProfile({required String name}) async {
    final result = await _remoteDataSource.updateProfile(name: name);
    return result.flatMap((userData) {
      final user = _userOrNull(userData, fallbackName: name);
      if (user == null) {
        return left(
          const ServerFailure(
              'Profile updated but no user record was returned'),
        );
      }
      return right(user);
    });
  }

  @override
  FutureEither<void> logout() {
    return _remoteDataSource.logout();
  }

  @override
  FutureEither<AppUser?> checkAuthState() async {
    final result = await _remoteDataSource.getCurrentUser();
    return result.map((userData) => _userOrNull(userData));
  }
}
