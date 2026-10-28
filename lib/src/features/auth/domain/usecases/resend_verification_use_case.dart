import 'package:cources/src/utils/utils.dart';
import 'package:cources/src/features/auth/domain/repositories/auth_repository.dart';

typedef ResendVerificationParams = ({String email});

class ResendVerificationUseCase
    implements UseCase<ResendVerificationParams, void> {
  ResendVerificationUseCase(this._repository);

  final AuthRepository _repository;

  @override
  FutureEither<void> call(ResendVerificationParams params) {
    final (:email) = params;
    return _repository.resendVerificationEmail(email: email);
  }
}
