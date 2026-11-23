import 'package:cources/src/utils/utils.dart';

/// Remote auth contract — hides AuthService / SDK details from repositories.
abstract class AuthRemoteDataSource {
  Stream<Map<String, dynamic>?> get authStateChanges;

  FutureEither<Map<String, dynamic>?> login({
    required String email,
    required String password,
  });

  FutureEither<Map<String, dynamic>?> signUp({
    required String name,
    required String email,
    required String password,
  });

  FutureEither<void> forgotPassword({required String email});

  FutureEither<void> resendVerificationEmail({required String email});

  FutureEither<Map<String, dynamic>?> verifyEmail({
    required String email,
    String? code,
    String? token,
  });

  FutureEither<void> resetPassword({
    required String email,
    required String token,
    required String password,
  });

  /// Forced first-login replacement of the admin-issued password
  /// (`POST /v1/auth/initial-password`).
  FutureEither<void> changeInitialPassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Voluntary change by the candidate (`POST /v1/auth/change-password`).
  /// Returns the refreshed user record.
  FutureEither<Map<String, dynamic>?> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  FutureEither<Map<String, dynamic>?> updateProfile({required String name});

  FutureEither<void> logout();

  FutureEither<Map<String, dynamic>?> getCurrentUser();
}
