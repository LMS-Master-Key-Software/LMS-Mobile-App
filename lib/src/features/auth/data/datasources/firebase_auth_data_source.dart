import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cources/src/utils/utils.dart';
import 'auth_remote_data_source.dart';

/// Firebase Authentication implementation of [AuthRemoteDataSource].
///
/// Uses Firebase Auth SDK for email/password auth while preserving the
/// existing [Map<String, dynamic>] interface contract so the repository
/// and BLoC layers remain unchanged.
class FirebaseAuthDataSource implements AuthRemoteDataSource {
  FirebaseAuthDataSource({fb.FirebaseAuth? auth}) : _injectedAuth = auth;

  final fb.FirebaseAuth? _injectedAuth;

  fb.FirebaseAuth get _auth {
    if (_injectedAuth != null) return _injectedAuth;
    return fb.FirebaseAuth.instance;
  }

  /// Maps [fb.FirebaseAuthException] codes into domain [Failure] types.
  static Failure _mapFirebaseException(fb.FirebaseAuthException e) {
    return switch (e.code) {
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' =>
        UnauthorizedFailure(e.message ?? 'Invalid email or password', error: e),
      'email-already-in-use' => ValidationFailure(
          e.message ?? 'An account already exists for this email',
          error: e),
      'invalid-email' =>
        ValidationFailure(e.message ?? 'Invalid email address', error: e),
      'invalid-action-code' || 'expired-action-code' => ValidationFailure(
          e.message ?? 'The verification link is invalid or expired',
          error: e),
      'weak-password' =>
        ValidationFailure(e.message ?? 'Password is too weak', error: e),
      'too-many-requests' => RateLimitFailure(
          e.message ?? 'Too many attempts. Please try again later',
          error: e),
      'network-request-failed' =>
        NetworkFailure('Network error. Check your connection.', error: e),
      _ => ServerFailure(e.message ?? 'Authentication failed', error: e),
    };
  }

  /// Wraps an action catching Firebase exceptions and converting them to [Failure].
  static Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on fb.FirebaseAuthException catch (e) {
      throw _mapFirebaseException(e);
    } catch (e, stack) {
      if (e is Failure) rethrow;
      final msg = e.toString();
      if (msg.contains('not-initialized') || msg.contains('No Firebase App')) {
        throw const ServerFailure('Firebase is not initialized');
      }
      throw Failure.fromException(e, stack);
    }
  }

  /// Convert a [fb.User] to the map contract expected by [AuthRepositoryImpl].
  static Map<String, dynamic>? _userMap(fb.User? user) {
    if (user == null) return null;
    return {
      'id': user.uid,
      'email': user.email ?? '',
      'name': user.displayName ?? '',
      'photoUrl': user.photoURL ?? '',
      'emailVerified': user.emailVerified,
      'email_verified': user.emailVerified,
    };
  }

  @override
  Stream<Map<String, dynamic>?> get authStateChanges {
    try {
      return _auth.authStateChanges().map(_userMap);
    } catch (_) {
      // In headless widget tests where Firebase is not initialized
      return const Stream.empty();
    }
  }

  @override
  FutureEither<Map<String, dynamic>?> login({
    required String email,
    required String password,
  }) async {
    return runTask(
      () => _guard(() async {
        final credential = await _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        return _userMap(credential.user);
      }),
      operation: 'auth.login',
      category: LogCategory.auth,
      context: {'method': 'firebase_email'},
      requiresNetwork: true,
    );
  }

  @override
  FutureEither<Map<String, dynamic>?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    return runTask(
      () => _guard(() async {
        final credential = await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        final user = credential.user;
        if (user != null && name.trim().isNotEmpty) {
          await user.updateDisplayName(name.trim());
          await user.reload();
        }
        return _userMap(_auth.currentUser ?? user);
      }),
      operation: 'auth.signUp',
      category: LogCategory.auth,
      context: {'method': 'firebase_email'},
      requiresNetwork: true,
    );
  }

  @override
  FutureEither<void> resendVerificationEmail({required String email}) async {
    return runTask(
      () => _guard(() async {
        final user = _auth.currentUser;
        if (user == null) {
          throw const UnauthorizedFailure('Sign in to verify your email.');
        }
        await user.reload();
        final refreshed = _auth.currentUser;
        if (refreshed?.emailVerified ?? false) {
          throw const ValidationFailure('Email is already verified.');
        }
        if (refreshed == null ||
            refreshed.email?.toLowerCase() != email.trim().toLowerCase()) {
          throw const UnauthorizedFailure('Sign in to verify your email.');
        }
        await refreshed.sendEmailVerification();
      }),
      operation: 'auth.resendVerificationEmail',
      category: LogCategory.auth,
      requiresNetwork: true,
    );
  }

  @override
  FutureEither<Map<String, dynamic>?> verifyEmail({
    required String email,
    String? code,
    String? token,
  }) async {
    return runTask(
      () => _guard(() async {
        final user = _auth.currentUser;
        if (user == null) {
          throw const UnauthorizedFailure('Sign in to verify your email.');
        }
        if (user.email?.toLowerCase() != email.trim().toLowerCase()) {
          throw const UnauthorizedFailure('Sign in to verify your email.');
        }
        // The browser may have already consumed the action code. This flow
        // only refreshes the signed-in user and never reapplies a link code.
        await user.reload();
        final refreshed = _auth.currentUser;
        if (refreshed == null ||
            refreshed.uid != user.uid ||
            refreshed.email?.toLowerCase() != email.trim().toLowerCase()) {
          throw const UnauthorizedFailure('Sign in to verify your email.');
        }
        if (!refreshed.emailVerified) {
          throw const ValidationFailure(
              'Email is not verified yet. Open the link and try again.');
        }
        return _userMap(refreshed);
      }),
      operation: 'auth.verifyEmail',
      category: LogCategory.auth,
      requiresNetwork: true,
    );
  }

  @override
  FutureEither<void> forgotPassword({required String email}) async {
    return runTask(
      () => _guard(() async {
        await _auth.sendPasswordResetEmail(email: email.trim());
      }),
      operation: 'auth.forgotPassword',
      category: LogCategory.auth,
      requiresNetwork: true,
    );
  }

  @override
  FutureEither<void> resetPassword({
    required String email,
    required String token,
    required String password,
  }) async {
    return runTask(
      () => _guard(() async {
        await _auth.confirmPasswordReset(
            code: token.trim(), newPassword: password);
      }),
      operation: 'auth.resetPassword',
      category: LogCategory.auth,
      requiresNetwork: true,
    );
  }

  @override
  FutureEither<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    return runTask(
      () => _guard(() async {
        final user = _auth.currentUser;
        if (user == null || user.email == null) {
          throw const UnauthorizedFailure('No authenticated user');
        }
        final credential = fb.EmailAuthProvider.credential(
          email: user.email!,
          password: currentPassword,
        );
        await user.reauthenticateWithCredential(credential);
        await user.updatePassword(newPassword);
      }),
      operation: 'auth.changePassword',
      category: LogCategory.auth,
      requiresNetwork: true,
    );
  }

  @override
  FutureEither<Map<String, dynamic>?> updateProfile({
    required String name,
  }) async {
    return runTask(
      () => _guard(() async {
        final user = _auth.currentUser;
        if (user == null) {
          throw const UnauthorizedFailure('No authenticated user');
        }
        await user.updateDisplayName(name.trim());
        await user.reload();
        return _userMap(_auth.currentUser);
      }),
      operation: 'auth.updateProfile',
      category: LogCategory.auth,
      requiresNetwork: true,
    );
  }

  @override
  FutureEither<void> logout() async {
    return runTask(
      () => _guard(() async {
        await _auth.signOut();
      }),
      operation: 'auth.logout',
      category: LogCategory.auth,
      requiresNetwork: false,
    );
  }

  @override
  FutureEither<Map<String, dynamic>?> getCurrentUser() async {
    return runTask(
      () => _guard(() async {
        try {
          final user = _auth.currentUser;
          if (user == null) return null;
          return _userMap(user);
        } catch (_) {
          return null;
        }
      }),
      operation: 'auth.getCurrentUser',
      category: LogCategory.auth,
    );
  }
}
