import 'package:cources/src/utils/utils.dart';
import 'package:cources/src/features/auth/domain/entities/auth_session.dart';
import 'package:cources/src/features/auth/domain/repositories/auth_repository.dart';

/// Record-shaped login credentials.
typedef LoginParams = ({String email, String password});

class LoginUseCase implements UseCase<LoginParams, AuthSession> {
  LoginUseCase(this._repository);

  final AuthRepository _repository;

  @override
  FutureEither<AuthSession> call(LoginParams params) {
    final (:email, :password) = params;
    return _repository.login(email: email, password: password);
  }
}
