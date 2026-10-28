import 'dart:async';

import 'package:cources/src/features/auth/domain/entities/user.dart';
import 'package:cources/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:cources/src/utils/typedefs.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void initializeMockApiRuntime() {
  dotenv
      .loadFromString(isOptional: true, mergeWith: const {'API_MODE': 'mock'});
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
  Completer<Either<Failure, AppUser>>? loginCompleter;

  int loginCalls = 0;
  int signUpCalls = 0;
  int resendCalls = 0;
  int verifyCalls = 0;
  int forgotCalls = 0;
  int resetCalls = 0;
  int changePasswordCalls = 0;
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

  @override
  FutureEither<AppUser> login({
    required String email,
    required String password,
  }) {
    loginCalls++;
    if (loginCompleter != null) return loginCompleter!.future;
    return Future.value(_result(user));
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
  FutureEither<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    changePasswordCalls++;
    return Future.value(_result(null));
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
