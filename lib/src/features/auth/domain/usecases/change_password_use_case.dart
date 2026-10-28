import 'package:cources/src/utils/utils.dart';
import 'package:cources/src/features/auth/domain/repositories/auth_repository.dart';

typedef ChangePasswordParams = ({
  String currentPassword,
  String newPassword,
});

class ChangePasswordUseCase implements UseCase<ChangePasswordParams, void> {
  ChangePasswordUseCase(this._repository);

  final AuthRepository _repository;

  @override
  FutureEither<void> call(ChangePasswordParams params) {
    final (:currentPassword, :newPassword) = params;
    return _repository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }
}
