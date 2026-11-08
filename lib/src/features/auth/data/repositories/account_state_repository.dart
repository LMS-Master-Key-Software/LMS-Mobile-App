import 'package:cources/src/services/api/api_contract.dart';
import 'package:cources/src/services/api/api_dto.dart';
import 'package:cources/src/services/api/backend_api_client.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:cources/src/utils/typedefs.dart';

/// Account gates are server-owned. A missing flag is an invalid response.
class AccountFlags {
  const AccountFlags(
      {required this.isNewlyRegistered, required this.profileComplete});

  final bool isNewlyRegistered;
  final bool profileComplete;

  factory AccountFlags.fromJson(Object? body) {
    final data = apiData(body);
    final first = data['is_newly_registered'];
    final complete = data['profile_complete'];
    if (first is bool && complete is bool) {
      return AccountFlags(isNewlyRegistered: first, profileComplete: complete);
    }

    // The Laravel API exposes the initial-password gate through `/v1/me`.
    // A null `password_changed_at` means the password has never been changed.
    if (data.containsKey('password_changed_at')) {
      final changedAt = data['password_changed_at'];
      if (changedAt != null && changedAt is! String) {
        throw const ServerFailure(
            'Account status is unavailable. Please try again.');
      }
      return AccountFlags(
        isNewlyRegistered: changedAt == null,
        profileComplete: true,
      );
    }

    throw const ServerFailure(
        'Account status is unavailable. Please try again.');
  }
}

class AccountStateRepository {
  AccountStateRepository({BackendApiClient? client})
      : _client = client ?? BackendApiClient();

  final BackendApiClient _client;

  FutureEither<AccountFlags> load() => _client.request(
        'GET',
        ApiContract.me,
        decode: AccountFlags.fromJson,
      );

  /// All three location fields are nullable. Only the server can complete the gate.
  FutureEither<AccountFlags> completeProfile({
    String? address,
    String? country,
    String? city,
  }) =>
      _client.request(
        'PATCH',
        ApiContract.profile,
        data: {
          'address': address,
          'country': country,
          'city': city,
        },
        decode: AccountFlags.fromJson,
      );
}
