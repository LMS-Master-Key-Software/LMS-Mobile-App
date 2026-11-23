import '../../../../services/api/auth_dto.dart';
import '../../../../utils/typedefs.dart';

/// The candidate's own account record.
///
/// Both calls are `/v1/me`: `GET` reads the whole record, `PATCH` writes the
/// only three fields the API accepts — `address`, `city` and `country`.
/// `name`, `email`, `phone` and `status` are read-only here; they are changed
/// by an administrator, never by the app.
abstract interface class ProfileRepository {
  /// `GET /v1/me`.
  FutureEither<UserDto> profile();

  /// `PATCH /v1/me`.
  ///
  /// Sends only the fields the request marks as set, so an untouched field is
  /// left alone rather than overwritten with `null`. Returns the updated
  /// record.
  FutureEither<UserDto> updateLocation(UpdateProfileLocationRequest request);
}
