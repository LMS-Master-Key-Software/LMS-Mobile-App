import 'package:cources/src/utils/utils.dart';
import 'package:cources/src/features/auth/domain/repositories/auth_repository.dart';

typedef ResetPasswordParams = ({
  String email,
  String token,
  String password,
});

class ResetPasswordUseCase implements UseCase<ResetPasswordParams, void> {
  ResetPasswordUseCase(this._repository);

  final AuthRepository _repository;

  @override
  FutureEither<void> call(ResetPasswordParams params) {
    final (:email, :token, :password) = params;
    return _repository.resetPassword(
      email: email,
      token: token,
      password: password,
    );
  }
}
