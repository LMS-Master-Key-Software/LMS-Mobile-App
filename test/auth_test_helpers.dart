import 'dart:async';

import 'package:cources/src/features/auth/domain/entities/auth_session.dart';
import 'package:cources/src/features/auth/domain/entities/user.dart';
import 'package:cources/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:cources/src/utils/typedefs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void initializeMockApiRuntime() {
  dotenv
      .loadFromString(isOptional: true, mergeWith: const {'API_MODE': 'mock'});
}

/// Pumps until `EasyLocalization` has finished reading its asset bundle.
///
/// Loading the translations is real async I/O. `pumpAndSettle` only drains
/// scheduled frames, so it can return while the read is still in flight —
/// and until it completes `EasyLocalization` renders an empty placeholder,
/// no route is built, and every `find.byType` on a screen fails with no
/// exception to explain it.
///
/// `runAsync` is what actually lets the read progress. The loop makes the
/// wait independent of how large the translation files are: adding a key used
/// to be enough to tip these tests over.
Future<void> settleLocalization(WidgetTester tester) async {
  for (var attempt = 0; attempt < 10; attempt++) {
    await tester.pumpAndSettle();
    if (find.byType(Scaffold, skipOffstage: false).evaluate().isNotEmpty) {
      return;
    }
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  }
  await tester.pumpAndSettle();
}

const verifiedUser = AppUser(
  id: 'user-1',
  email: 'candidate@example.com',
  name: 'Candidate One',
  emailVerified: true,
);

const unverifiedUser = AppUser(
  id: 'user-2',
  email: 'new@example.com',
  name: 'New Candidate',
  emailVerified: false,
);

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AppUser? user}) : user = user ?? verifiedUser;

  AppUser user;
  Failure? failure;
  AppUser? restoredUser;
  bool restoreFails = false;
  Completer<Either<Failure, AuthSession>>? loginCompleter;
  Completer<Either<Failure, void>>? changePasswordCompleter;
  Completer<Either<Failure, AppUser>>? voluntaryChangeCompleter;

  int loginCalls = 0;
  int signUpCalls = 0;
  int resendCalls = 0;
  int verifyCalls = 0;
  int forgotCalls = 0;
  int resetCalls = 0;
  int changePasswordCalls = 0;
  int voluntaryChangeCalls = 0;
  int updateProfileCalls = 0;
  int logoutCalls = 0;

  final StreamController<AppUser?> _authState =
      StreamController<AppUser?>.broadcast();

  @override
  Stream<AppUser?> get onAuthStateChanged => _authState.stream;

  Future<void> emitAuthState(AppUser? user) async {
    _authState.add(user);
    await Future<void>.delayed(Duration.zero);
  }

  Either<Failure, T> _result<T>(T value) =>
      failure == null ? right(value) : left(failure!);

  /// Set to drive the pending-initial-password branch of `LoginCubit`.
  bool requiresPasswordChange = false;

  @override
  FutureEither<AuthSession> login({
    required String email,
    required String password,
  }) {
    loginCalls++;
    if (loginCompleter != null) return loginCompleter!.future;
    return Future.value(_result(AuthSession(
      user: user,
      requiresPasswordChange: requiresPasswordChange,
    )));
  }

  @override
  FutureEither<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) {
    signUpCalls++;
    return Future.value(_result(
      AppUser(
        id: user.id,
        email: email,
        name: name,
        emailVerified: false,
      ),
    ));
  }

  @override
  FutureEither<void> resendVerificationEmail({required String email}) {
    resendCalls++;
    return Future.value(_result(null));
  }

  @override
  FutureEither<AppUser> verifyEmail({
    required String email,
    String? code,
    String? token,
  }) {
    verifyCalls++;
    return Future.value(_result(AppUser(
      id: user.id,
      email: email,
      name: user.name,
      emailVerified: true,
    )));
  }

  @override
  FutureEither<void> forgotPassword({required String email}) {
    forgotCalls++;
    return Future.value(_result(null));
  }

  @override
  FutureEither<void> resetPassword({
    required String email,
    required String token,
    required String password,
  }) {
    resetCalls++;
    return Future.value(_result(null));
  }

  @override
  FutureEither<void> changeInitialPassword({
    required String currentPassword,
    required String newPassword,
  }) {
    changePasswordCalls++;
    if (changePasswordCompleter != null) {
      return changePasswordCompleter!.future;
    }
    return Future.value(_result<void>(null));
  }

  @override
  FutureEither<AppUser> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    voluntaryChangeCalls++;
    if (voluntaryChangeCompleter != null) {
      return voluntaryChangeCompleter!.future;
    }
    return Future.value(_result(user));
  }

  @override
  FutureEither<AppUser> updateProfile({required String name}) {
    updateProfileCalls++;
    return Future.value(_result(AppUser(
      id: user.id,
      email: user.email,
      name: name,
      emailVerified: user.emailVerified,
    )));
  }

  @override
  FutureEither<void> logout() {
    logoutCalls++;
    _authState.add(null);
    return Future.value(_result(null));
  }

  @override
  FutureEither<AppUser?> checkAuthState() {
    if (restoreFails) {
      return Future.value(left(const ServerFailure('offline')));
    }
    return Future.value(right(restoredUser));
  }

  Future<void> dispose() => _authState.close();
}
