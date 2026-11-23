import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../utils/failure.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

sealed class LoginState {
  const LoginState();

  bool get isLoading => this is LoginSubmitting;
}

final class LoginIdle extends LoginState {
  const LoginIdle();
}

final class LoginSubmitting extends LoginState {
  const LoginSubmitting();
}

/// Signed in with an active account; continue to Home.
final class LoginSucceeded extends LoginState {
  const LoginSucceeded(this.user);

  final AppUser user;
}

/// Signed in, but the admin-issued password must be replaced first.
///
/// The short-lived token is already stored. The candidate goes to S009 and
/// cannot bypass it.
final class LoginRequiresPasswordChange extends LoginState {
  const LoginRequiresPasswordChange(this.user);

  final AppUser user;
}

final class LoginFailed extends LoginState {
  const LoginFailed(this.failure);

  final Failure failure;

  String? errorFor(String field) => switch (failure) {
        final ValidationFailure validation => validation.errorFor(field),
        _ => null,
      };

  bool get hasFieldErrors => switch (failure) {
        final ValidationFailure validation => validation.fieldErrors.isNotEmpty,
        _ => false,
      };
}

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._repository) : super(const LoginIdle());

  final AuthRepository _repository;

  Future<void> submit({
    required String email,
    required String password,
  }) async {
    if (state.isLoading) return;
    emit(const LoginSubmitting());

    final result = await _repository.login(email: email, password: password);
    if (isClosed) return;

    result.fold(
      (failure) => emit(LoginFailed(failure)),
      (session) => emit(_outcome(session)),
    );
  }

  /// Pending accounts never reach Home: the initial password comes first.
  static LoginState _outcome(AuthSession session) =>
      session.requiresPasswordChange
          ? LoginRequiresPasswordChange(session.user)
          : LoginSucceeded(session.user);

  void reset() {
    if (!state.isLoading) emit(const LoginIdle());
  }
}
