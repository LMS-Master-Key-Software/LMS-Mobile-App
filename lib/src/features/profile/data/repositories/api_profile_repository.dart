import 'package:fpdart/fpdart.dart';

import '../../../../services/api/api_contract.dart';
import '../../../../services/api/auth_dto.dart';
import '../../../../services/api/backend_api_client.dart';
import '../../../../utils/failure.dart';
import '../../../../utils/typedefs.dart';
import '../../domain/repositories/profile_repository.dart';

/// `GET /v1/me` and `PATCH /v1/me`.
///
/// The update used to target `/v1/candidate/profile`, which the API does not
/// serve. Both operations now use the single `/v1/me` route the backend
/// actually exposes.
class ApiProfileRepository implements ProfileRepository {
  const ApiProfileRepository(this._client);

  final BackendApiClient _client;

  @override
  FutureEither<UserDto> profile() => _client.request(
        'GET',
        ApiContract.me,
        decode: UserDto.fromJson,
      );

  @override
  FutureEither<UserDto> updateLocation(
    UpdateProfileLocationRequest request,
  ) async {
    // An empty body would ask the server to change nothing; the caller has
    // nothing to save, so this is a programming error, not a network one.
    if (request.isEmpty) {
      return left(const ValidationFailure('There is nothing to save.'));
    }
    return _client.request(
      'PATCH',
      ApiContract.me,
      data: request.toJson(),
      decode: UserDto.fromJson,
    );
  }
}
