import 'dart:async';

import 'package:cources/src/features/auth/domain/entities/user.dart';
import 'package:cources/src/features/auth/presentation/providers/auth_bloc.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  group('AuthBloc', () {
    late FakeAuthRepository repository;
    late AuthBloc bloc;

    setUp(() {
      repository = FakeAuthRepository();
      bloc = AuthBloc(repository: repository);
    });

    tearDown(() async {
      await bloc.close();
      await repository.dispose();
    });

    test('login emits loading then success without a BuildContext', () async {
      final states = <AuthState>[];
      final subscription = bloc.stream.listen(states.add);

      bloc.add(const LoginRequested(
        email: 'candidate@example.com',
        password: 'Password1',
      ));
      await bloc.stream.firstWhere((state) => state is AuthSuccess);
      await subscription.cancel();

      expect(states.first, isA<AuthLoading>());
      expect((states.first as AuthLoading).operation, AuthOperation.login);
      final success = states.whereType<AuthSuccess>().single;
      expect(success.user?.email, 'candidate@example.com');
      expect(repository.loginCalls, 1);
    });

    test('login failure maps the repository failure', () async {
      repository.failure = const ServerFailure('Invalid credentials');

      final success = bloc.stream.firstWhere((state) => state is AuthFailure);
      bloc.add(const LoginRequested(
        email: 'candidate@example.com',
        password: 'wrong',
      ));

      final state = await success as AuthFailure;
      expect(state.operation, AuthOperation.login);
      expect(state.failure.message, 'Invalid credentials');
    });

    test('signup returns an unverified user and a verification message',
        () async {
      final future = bloc.stream.firstWhere((state) => state is AuthSuccess);
      bloc.add(const SignUpRequested(
        name: 'New Candidate',
        email: 'new@example.com',
        password: 'Password1',
      ));

      final state = await future as AuthSuccess;
      expect(state.operation, AuthOperation.signup);
      expect(state.user?.emailVerified, isFalse);
      expect(state.email, 'new@example.com');
    });

    test('email and password flows complete successfully', () async {
      final forgotFuture =
          bloc.stream.firstWhere((state) => state is AuthSuccess);
      bloc.add(const ForgotPasswordRequested(email: 'candidate@example.com'));
      final forgot = await forgotFuture as AuthSuccess;
      expect(forgot.operation, AuthOperation.forgotPassword);

      final resendFuture =
          bloc.stream.firstWhere((state) => state is AuthSuccess);
      bloc.add(const ResendVerificationRequested(email: 'new@example.com'));
      final resend = await resendFuture as AuthSuccess;
      expect(resend.operation, AuthOperation.resendVerification);

      final verifyFuture =
          bloc.stream.firstWhere((state) => state is AuthSuccess);
      bloc.add(const VerifyEmailRequested(
        email: 'new@example.com',
        code: '123456',
      ));
      final verify = await verifyFuture as AuthSuccess;
      expect(verify.operation, AuthOperation.verifyEmail);
      expect(verify.user?.emailVerified, isTrue);

      final resetFuture =
          bloc.stream.firstWhere((state) => state is AuthSuccess);
      bloc.add(const ResetPasswordRequested(
        email: 'candidate@example.com',
        token: 'token',
        password: 'Password2',
      ));
      final reset = await resetFuture as AuthSuccess;
      expect(reset.operation, AuthOperation.resetPassword);

      final changedFuture =
          bloc.stream.firstWhere((state) => state is AuthSuccess);
      bloc.add(const ChangePasswordRequested(
        currentPassword: 'Password2',
        newPassword: 'Password3',
      ));
      final changed = await changedFuture as AuthSuccess;
      expect(changed.operation, AuthOperation.changePassword);

      final updatedFuture =
          bloc.stream.firstWhere((state) => state is AuthSuccess);
      bloc.add(const UpdateProfileRequested(name: 'Updated Name'));
      final updated = await updatedFuture as AuthSuccess;
      expect(updated.operation, AuthOperation.updateProfile);
      expect(updated.user?.name, 'Updated Name');
    });

    test('a second request is ignored while another is loading', () async {
      final completer = Completer<Either<Failure, AppUser>>();
      repository.loginCompleter = completer;

      bloc.add(const LoginRequested(
        email: 'candidate@example.com',
        password: 'Password1',
      ));
      await bloc.stream.firstWhere((state) => state is AuthLoading);
      bloc.add(const LoginRequested(
        email: 'other@example.com',
        password: 'Password1',
      ));
      await Future<void>.delayed(Duration.zero);
      expect(repository.loginCalls, 1);

      completer.complete(right(verifiedUser));
      await bloc.stream.firstWhere((state) => state is AuthSuccess);
    });
  });
}
