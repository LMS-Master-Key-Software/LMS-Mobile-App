import 'package:cources/src/imports/core_imports.dart';
import 'package:cources/src/features/auth/data/datasources/auth_remote_data_source.dart';

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({AuthService? authService})
      : _authService = authService ?? AuthService.instance;

  final AuthService _authService;

  @override
  Stream<Map<String, dynamic>?> get authStateChanges =>
      _authService.authStateChanges;

  @override
  FutureEither<Map<String, dynamic>?> login({
    required String email,
    required String password,
  }) =>
      _authService.login(email: email, password: password);

  @override
  FutureEither<Map<String, dynamic>?> signUp({
    required String name,
    required String email,
    required String password,
  }) =>
      _authService.signUp(name: name, email: email, password: password);

  @override
  FutureEither<void> forgotPassword({required String email}) =>
      _authService.forgotPassword(email: email);

  @override
  FutureEither<void> resendVerificationEmail({required String email}) =>
      _authService.resendVerificationEmail(email: email);

  @override
  FutureEither<Map<String, dynamic>?> verifyEmail({
    required String email,
    String? code,
    String? token,
  }) =>
      _authService.verifyEmail(email: email, code: code, token: token);

  @override
  FutureEither<void> resetPassword({
    required String email,
    required String token,
    required String password,
  }) =>
      _authService.resetPassword(
        email: email,
        token: token,
        password: password,
      );

  @override
  FutureEither<void> changeInitialPassword({
    required String currentPassword,
    required String newPassword,
  }) =>
      _authService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

  @override
  FutureEither<Map<String, dynamic>?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final result = await _authService.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    return result.map((_) => null);
  }

  @override
  FutureEither<Map<String, dynamic>?> updateProfile({required String name}) =>
      _authService.updateProfile(name: name);

  @override
  FutureEither<void> logout() => _authService.logout();

  @override
  FutureEither<Map<String, dynamic>?> getCurrentUser() =>
      _authService.getCurrentUser();
}
