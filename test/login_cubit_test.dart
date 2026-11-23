import 'dart:async';

import 'package:cources/src/features/auth/domain/entities/auth_session.dart';
import 'package:cources/src/features/auth/presentation/providers/login_cubit.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import 'auth_test_helpers.dart';

void main() {
  test('login emits submitting then succeeds', () async {
    final repository = FakeAuthRepository();
    addTearDown(repository.dispose);
    final cubit = LoginCubit(repository);
    addTearDown(cubit.close);

    final states = <LoginState>[];
    final subscription = cubit.stream.listen(states.add);

    await cubit.submit(
      email: 'candidate@example.com',
      password: 'Password1',
    );
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();

    expect(states.first, isA<LoginSubmitting>());
    expect(states.last, isA<LoginSucceeded>());
    expect(repository.loginCalls, 1);
  });

  test('login exposes validation field errors from the server', () async {
    final repository = FakeAuthRepository()
      ..failure = const ValidationFailure(
        'Check the form.',
        fieldErrors: {
          'email': ['The email field is required.'],
          'password': ['The password field is required.'],
        },
      );
    addTearDown(repository.dispose);
    final cubit = LoginCubit(repository);
    addTearDown(cubit.close);

    await cubit.submit(email: '', password: '');

    final state = cubit.state;
    expect(state, isA<LoginFailed>());
    if (state is! LoginFailed) return;
    expect(state.hasFieldErrors, isTrue);
    expect(state.errorFor('email'), 'The email field is required.');
    expect(state.errorFor('password'), 'The password field is required.');
  });

  test('generic failures do not report field errors', () async {
    final repository = FakeAuthRepository()
      ..failure = const NetworkFailure('No connection.');
    addTearDown(repository.dispose);
    final cubit = LoginCubit(repository);
    addTearDown(cubit.close);

    await cubit.submit(email: 'candidate@example.com', password: 'Password1');

    final state = cubit.state;
    expect(state, isA<LoginFailed>());
    if (state is! LoginFailed) return;
    expect(state.hasFieldErrors, isFalse);
    expect(state.failure, isA<NetworkFailure>());
  });

  test('a pending account is routed to the initial password screen', () async {
    final repository = FakeAuthRepository()..requiresPasswordChange = true;
    addTearDown(repository.dispose);
    final cubit = LoginCubit(repository);
    addTearDown(cubit.close);

    await cubit.submit(email: 'candidate@example.com', password: 'Temp1234');

    expect(cubit.state, isA<LoginRequiresPasswordChange>());
    expect(cubit.state, isNot(isA<LoginSucceeded>()));
  });

  test('an active account goes straight to home', () async {
    final repository = FakeAuthRepository()..requiresPasswordChange = false;
    addTearDown(repository.dispose);
    final cubit = LoginCubit(repository);
    addTearDown(cubit.close);

    await cubit.submit(email: 'candidate@example.com', password: 'Password1');

    expect(cubit.state, isA<LoginSucceeded>());
  });

  test('a second submission is ignored while the first is loading', () async {
    final completer = Completer<Either<Failure, AuthSession>>();
    final repository = FakeAuthRepository()..loginCompleter = completer;
    addTearDown(repository.dispose);
    final cubit = LoginCubit(repository);
    addTearDown(cubit.close);

    final first = cubit.submit(
      email: 'candidate@example.com',
      password: 'Password1',
    );
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state, isA<LoginSubmitting>());

    await cubit.submit(
      email: 'other@example.com',
      password: 'Password1',
    );
    expect(repository.loginCalls, 1);

    completer.complete(right(const AuthSession(user: verifiedUser)));
    await first;
    expect(cubit.state, isA<LoginSucceeded>());
  });
}
