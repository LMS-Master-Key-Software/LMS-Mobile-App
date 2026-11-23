import 'package:fpdart/fpdart.dart';

import 'package:cources/src/services/api/api_contract.dart';
import 'package:cources/src/services/api/auth_dto.dart';
import 'package:cources/src/services/api/api_dto.dart';
import 'package:cources/src/services/api/backend_api_client.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:cources/src/utils/typedefs.dart';

/// Account gates are server-owned. A missing flag is an invalid response.
class AccountFlags {
  const AccountFlags({
    required this.isNewlyRegistered,
    required this.profileComplete,
    this.status = AccountStatus.unknown,
  });

  final bool isNewlyRegistered;
  final bool profileComplete;

  /// Account state as `GET /v1/me` reports it.
  ///
  /// This is the only place the app learns that an administrator suspended
  /// the candidate *after* sign-in, or bound the account to another
  /// installation. Ignoring it leaves a suspended candidate working until
  /// some other call happens to fail.
  final AccountStatus status;

  factory AccountFlags.fromJson(Object? body) {
    final data = apiData(body);
    final status = AccountStatus.parse(
      data['status'] is String ? data['status'] as String : null,
    );
    final first = data['is_newly_registered'];
    final complete = data['profile_complete'];
    if (first is bool && complete is bool) {
      return AccountFlags(
        isNewlyRegistered: first,
        profileComplete: complete,
        status: status,
      );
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
        status: status,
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

  /// A terminal account status is returned as its typed failure, so the one
  /// place that decides destinations (`handleApiFailure`) keeps deciding
  /// them — rather than this returning "fine" for a suspended candidate.
  FutureEither<AccountFlags> load() async {
    final result = await _client.request(
      'GET',
      ApiContract.me,
      decode: AccountFlags.fromJson,
    );
    return result.flatMap((flags) => switch (flags.status) {
          AccountStatus.suspended => left(const AccountSuspendedFailure(
              'Your account has been suspended. Contact support for help.',
            )),
          AccountStatus.otherDevice => left(const DeviceResetRequiredFailure(
              'This account is already active on another device.',
            )),
          _ => right(flags),
        });
  }

  /// All three location fields are nullable. Only the server can complete the
  /// gate.
  ///
  /// Targets `PATCH /v1/me`: the former `/v1/candidate/profile` is not a route
  /// on this API, so this call used to 404 on every attempt.
  FutureEither<AccountFlags> completeProfile({
    String? address,
    String? country,
    String? city,
  }) =>
      _client.request(
        'PATCH',
        ApiContract.me,
        data: UpdateProfileLocationRequest.replaceAll(
          address: address,
          city: city,
          country: country,
        ).toJson(),
        decode: AccountFlags.fromJson,
      );
}
