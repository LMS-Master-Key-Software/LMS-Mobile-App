import 'package:cources/src/utils/utils.dart';
import 'package:cources/src/features/auth/domain/entities/auth_session.dart';
import 'package:cources/src/features/auth/domain/entities/user.dart';

abstract class AuthRepository {
  /// Stream of auth state changes. Emits AppUser when authenticated, null when not.
  Stream<AppUser?> get onAuthStateChanged;

  /// Sign in with email and password.
  ///
  /// Returns the session, not just the user: the caller must know whether the
  /// initial password still has to be replaced. A suspended or other-device
  /// account fails with `AccountSuspendedFailure` / `DeviceResetRequiredFailure`
  /// and no token is kept.
  FutureEither<AuthSession> login({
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

  /// Replace the admin-issued password on first login.
  ///
  /// Forced: until it succeeds, `GET /v1/me` keeps reporting the account as
  /// newly registered and every gate sends the candidate back here.
  FutureEither<void> changeInitialPassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Change the password of the authenticated user, at their own initiative.
  ///
  /// Reached from account settings, not from a gate. Returns the refreshed
  /// user so the caller can show the new `password_changed_at`.
  FutureEither<AppUser> changePassword({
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
