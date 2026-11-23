import 'dart:async';

import 'package:cources/src/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:cources/src/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:cources/src/features/auth/domain/entities/user.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:cources/src/utils/typedefs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeRemoteDataSource implements AuthRemoteDataSource {
  Map<String, dynamic>? loginData;
  Map<String, dynamic>? signUpData;
  Map<String, dynamic>? verifyData;
  Map<String, dynamic>? currentData;
  Map<String, dynamic>? updateData;
  Failure? failure;
  int resendCalls = 0;
  int resetCalls = 0;
  int changeCalls = 0;

  final StreamController<Map<String, dynamic>?> _state =
      StreamController<Map<String, dynamic>?>.broadcast();

  @override
  Stream<Map<String, dynamic>?> get authStateChanges => _state.stream;

  Either<Failure, T> _result<T>(T value) =>
      failure == null ? right(value) : left(failure!);

  @override
  FutureEither<Map<String, dynamic>?> login({
    required String email,
    required String password,
  }) =>
      Future.value(_result(loginData));

  @override
  FutureEither<Map<String, dynamic>?> signUp({
    required String name,
    required String email,
    required String password,
  }) =>
      Future.value(_result(signUpData));

  @override
  FutureEither<void> forgotPassword({required String email}) =>
      Future.value(_result(null));

  @override
  FutureEither<void> resendVerificationEmail({required String email}) {
    resendCalls++;
    return Future.value(_result(null));
  }

  @override
  FutureEither<Map<String, dynamic>?> verifyEmail({
    required String email,
    String? code,
    String? token,
  }) =>
      Future.value(_result(verifyData));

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
    changeCalls++;
    return Future.value(_result(null));
  }

  @override
  FutureEither<Map<String, dynamic>?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    changeCalls++;
    return Future.value(_result(updateData));
  }

  @override
  FutureEither<Map<String, dynamic>?> updateProfile({required String name}) =>
      Future.value(_result(updateData));

  @override
  FutureEither<void> logout() => Future.value(_result(null));

  @override
  FutureEither<Map<String, dynamic>?> getCurrentUser() =>
      Future.value(_result(currentData));
}

void main() {
  group('AuthRepositoryImpl', () {
    late _FakeRemoteDataSource remote;
    late AuthRepositoryImpl repository;

    setUp(() {
      remote = _FakeRemoteDataSource();
      repository = AuthRepositoryImpl(remoteDataSource: remote);
    });

    test('login maps the backend user and applies the email fallback',
        () async {
      remote.loginData = {'id': 'u1', 'name': 'Candidate'};

      final result = await repository.login(
        email: 'user@example.com',
        password: 'Password1',
      );

      final session = result.getRight().toNullable();
      expect(session?.user.email, 'user@example.com');
      expect(session?.user.name, 'Candidate');
    });

    test('login fails when the backend returns no user record', () async {
      remote.loginData = null;

      final result = await repository.login(
        email: 'user@example.com',
        password: 'Password1',
      );

      expect(result.isLeft(), isTrue);
    });

    test('new registrations are never treated as verified', () async {
      remote.signUpData = {
        'id': 'u2',
        'email': 'new@example.com',
        'email_verified_at': '2026-01-01T00:00:00Z',
      };

      final result = await repository.signUp(
        name: 'New Candidate',
        email: 'new@example.com',
        password: 'Password1',
      );

      expect(result.getRight().toNullable()?.emailVerified, isFalse);
    });

    test('verification refreshes the session and marks the email verified',
        () async {
      remote.verifyData = {'id': 'u2', 'email': 'new@example.com'};
      remote.currentData = {'id': 'u2', 'email': 'new@example.com'};

      final result = await repository.verifyEmail(
        email: 'new@example.com',
        code: '123456',
      );

      final user = result.getRight().toNullable();
      expect(user?.emailVerified, isTrue);
    });

    test('verification never turns an explicit backend false into true',
        () async {
      remote.verifyData = {'id': 'u2', 'email': 'new@example.com'};
      remote.currentData = {
        'id': 'u2',
        'email': 'new@example.com',
        'email_verified_at': null,
      };

      final result = await repository.verifyEmail(
        email: 'new@example.com',
        code: '123456',
      );

      expect(result.getRight().toNullable()?.emailVerified, isFalse);
    });

    test('verification failure is propagated without inventing a user',
        () async {
      remote.failure = const ServerFailure('Invalid code');

      final result = await repository.verifyEmail(
        email: 'new@example.com',
        code: '000000',
      );

      expect(result.isLeft(), isTrue);
      expect(result.getLeft().toNullable()?.message, 'Invalid code');
    });

    test('profile update fails when the backend returns no user', () async {
      remote.updateData = null;

      final result = await repository.updateProfile(name: 'Updated');

      expect(result.isLeft(), isTrue);
    });

    test('password and verification commands are forwarded', () async {
      await repository.resendVerificationEmail(email: 'user@example.com');
      await repository.resetPassword(
        email: 'user@example.com',
        token: 'token',
        password: 'Password1',
      );
      await repository.changePassword(
        currentPassword: 'Password1',
        newPassword: 'Password2',
      );

      expect(remote.resendCalls, 1);
      expect(remote.resetCalls, 1);
      expect(remote.changeCalls, 1);
    });

    test('auth stream maps backend payloads to AppUser', () async {
      final userFuture = repository.onAuthStateChanged.first;
      remote._state.add({'id': 'u3', 'email': 'stream@example.com'});

      final user = await userFuture;
      expect(user, isA<AppUser>());
      expect(user?.email, 'stream@example.com');
    });
  });
}
