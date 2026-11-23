import 'dart:async';

import 'package:cources/src/features/auth/presentation/providers/initial_password_cubit.dart';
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

  test('rejects a mismatched confirmation before calling the API', () async {
    final repository = FakeAuthRepository();
    addTearDown(repository.dispose);
    final cubit = InitialPasswordCubit(repository);
    addTearDown(cubit.close);

    await cubit.submit(
      currentPassword: 'Password1',
      newPassword: 'Password2',
      confirmPassword: 'Password3',
    );

    final state = cubit.state;
    expect(state, isA<InitialPasswordFailed>());
    if (state is! InitialPasswordFailed) return;
    expect(state.hasFieldErrors, isTrue);
    expect(state.errorFor('password_confirmation'), isNotEmpty);
    expect(repository.changePasswordCalls, 0);
  });

  test('submits the new password and succeeds', () async {
    final repository = FakeAuthRepository();
    addTearDown(repository.dispose);
    final cubit = InitialPasswordCubit(repository);
    addTearDown(cubit.close);

    final states = <InitialPasswordState>[];
    final subscription = cubit.stream.listen(states.add);

    await cubit.submit(
      currentPassword: 'Password1',
      newPassword: 'Password2',
      confirmPassword: 'Password2',
    );
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();

    expect(states.first, isA<InitialPasswordSubmitting>());
    expect(states.last, isA<InitialPasswordSucceeded>());
    expect(repository.changePasswordCalls, 1);
  });

  test('maps server field errors to the form', () async {
    final repository = FakeAuthRepository()
      ..failure = const ValidationFailure(
        'Check the form.',
        fieldErrors: {
          'current_password': ['The current password is incorrect.'],
          'password': ['The password must be at least 8 characters.'],
        },
      );
    addTearDown(repository.dispose);
    final cubit = InitialPasswordCubit(repository);
    addTearDown(cubit.close);

    await cubit.submit(
      currentPassword: 'wrong',
      newPassword: 'Password2',
      confirmPassword: 'Password2',
    );

    final state = cubit.state;
    expect(state, isA<InitialPasswordFailed>());
    if (state is! InitialPasswordFailed) return;
    expect(state.errorFor('current_password'),
        'The current password is incorrect.');
    expect(state.errorFor('password'),
        'The password must be at least 8 characters.');
  });

  test('stays loading until the repository responds', () async {
    final completer = Completer<Either<Failure, void>>();
    final repository = FakeAuthRepository()
      ..changePasswordCompleter = completer;
    addTearDown(repository.dispose);
    final cubit = InitialPasswordCubit(repository);
    addTearDown(cubit.close);

    final future = cubit.submit(
      currentPassword: 'Password1',
      newPassword: 'Password2',
      confirmPassword: 'Password2',
    );
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state, isA<InitialPasswordSubmitting>());

    completer.complete(right(null));
    await future;
    expect(cubit.state, isA<InitialPasswordSucceeded>());
  });
}
