import 'package:cources/src/features/auth/presentation/providers/auth_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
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

      final updatedFuture =
          bloc.stream.firstWhere((state) => state is AuthSuccess);
      bloc.add(const UpdateProfileRequested(name: 'Updated Name'));
      final updated = await updatedFuture as AuthSuccess;
      expect(updated.operation, AuthOperation.updateProfile);
      expect(updated.user?.name, 'Updated Name');
    });
  });
}
