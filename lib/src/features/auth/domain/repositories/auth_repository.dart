import 'package:cources/src/utils/utils.dart';
import 'package:cources/src/features/auth/domain/entities/user.dart';

abstract class AuthRepository {
  /// Stream of auth state changes. Emits AppUser when authenticated, null when not.
  Stream<AppUser?> get onAuthStateChanged;

  /// Sign in with email and password.
  FutureEither<AppUser> login({
    required String email,
    required String password,
  });

  /// Register an account. New accounts must verify their email.
  FutureEither<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  });

  /// Re-send the email verification message.
  FutureEither<void> resendVerificationEmail({required String email});

  /// Confirm an email using an OTP code or a signed link token.
  FutureEither<AppUser> verifyEmail({
    required String email,
    String? code,
    String? token,
  });

  /// Request a password reset link.
  FutureEither<void> forgotPassword({required String email});

  /// Complete a password reset using the token from the email link.
  FutureEither<void> resetPassword({
    required String email,
    required String token,
    required String password,
  });

  /// Change the password for the authenticated user.
  FutureEither<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Update the authenticated user's display name.
  FutureEither<AppUser> updateProfile({required String name});

  /// Sign out the current user.
  FutureEither<void> logout();

  /// Restore the authenticated session from the native token / cookie.
  FutureEither<AppUser?> checkAuthState();
}
