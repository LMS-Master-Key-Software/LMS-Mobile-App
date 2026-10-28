import 'package:cources/src/utils/utils.dart';
import 'package:cources/src/features/auth/domain/entities/user.dart';
import 'package:cources/src/features/auth/domain/repositories/auth_repository.dart';

typedef UpdateProfileParams = ({String name});

class UpdateProfileUseCase implements UseCase<UpdateProfileParams, AppUser> {
  UpdateProfileUseCase(this._repository);

  final AuthRepository _repository;

  @override
  FutureEither<AppUser> call(UpdateProfileParams params) {
    final (:name) = params;
    return _repository.updateProfile(name: name);
  }
}
