import 'package:fpdart/fpdart.dart';

import '../../../../services/api/auth_dto.dart';
import '../../../../services/mock/mock_api.dart';
import '../../../../utils/failure.dart';
import '../../../../utils/typedefs.dart';
import '../../domain/repositories/profile_repository.dart';

/// Serves `assets/mock_api/profile.json` as a `/v1/me` record.
///
/// The fixture predates this endpoint and is flat: it has no `status` and
/// keeps `address` / `city` / `country` at the top level rather than under
/// `candidate_profile`. It is shared with `MockAccountRepository`, so rather
/// than reshape the file this adapts it, and the real DTO stays strict.
///
/// Edits are held in memory for the session so the edit screen behaves the
/// same way it does against the API.
class MockProfileRepository implements ProfileRepository {
  MockProfileRepository(this._api);

  final MockApi _api;

  CandidateLocationDto? _location;
  bool _edited = false;

  @override
  FutureEither<UserDto> profile() async {
    final result = await _api.read('profile');
    return result.flatMap((body) {
      try {
        return right(_adapt(body));
      } catch (error, stackTrace) {
        return left(Failure.fromException(error, stackTrace));
      }
    });
  }

  @override
  FutureEither<UserDto> updateLocation(
    UpdateProfileLocationRequest request,
  ) async {
    if (request.isEmpty) {
      return left(const ValidationFailure('There is nothing to save.'));
    }
    final current = await profile();
    return current.map((user) {
      final before = user.candidateProfile;
      // Apply exactly the semantics of the real endpoint: an unchanged field
      // keeps its value, a set field overwrites it, including with null.
      String? resolve(PatchField<String> field, String? existing) =>
          switch (field) {
            PatchSet<String>(:final value) => value,
            PatchUnchanged<String>() => existing,
          };
      _location = CandidateLocationDto(
        id: before?.id ?? 'mock_profile',
        address: resolve(request.address, before?.address),
        city: resolve(request.city, before?.city),
        country: resolve(request.country, before?.country),
      );
      _edited = true;
      return user.withLocation(_location);
    });
  }

  UserDto _adapt(Object? body) {
    final root = body is Map ? body : const <String, Object?>{};
    final data = root['data'] is Map ? root['data'] as Map : root;
    String? text(String key) {
      final value = data[key];
      if (value is! String) return null;
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }

    final user = UserDto.fromJson({
      'data': {
        'id': '${data['id'] ?? 'mock_profile'}',
        'name': text('name') ?? 'Candidate',
        'email': text('email') ?? 'candidate@example.com',
        // Absent from the fixture; the mock candidate is a working account.
        'status': text('status') ?? 'active',
        'phone': text('phone'),
        'password_changed_at': text('password_changed_at'),
        'candidate_profile': {
          'id': '${data['candidate_profile_id'] ?? 'mock_profile'}',
          'address': text('address'),
          'city': text('city'),
          'country': text('country'),
        },
      },
    });
    return _edited ? user.withLocation(_location) : user;
  }
}
