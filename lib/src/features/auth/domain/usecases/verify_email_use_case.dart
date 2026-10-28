import 'package:cources/src/utils/utils.dart';
import 'package:cources/src/features/auth/domain/entities/user.dart';
import 'package:cources/src/features/auth/domain/repositories/auth_repository.dart';

typedef VerifyEmailParams = ({String email, String? code, String? token});

class VerifyEmailUseCase implements UseCase<VerifyEmailParams, AppUser> {
  VerifyEmailUseCase(this._repository);

  final AuthRepository _repository;

  @override
  FutureEither<AppUser> call(VerifyEmailParams params) {
    final (:email, :code, :token) = params;
    return _repository.verifyEmail(email: email, code: code, token: token);
  }
}
