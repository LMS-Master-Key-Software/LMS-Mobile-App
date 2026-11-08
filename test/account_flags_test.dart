import 'package:cources/src/features/auth/data/repositories/account_state_repository.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('account flags require explicit server booleans', () {
    final flags = AccountFlags.fromJson({
      'data': {'is_newly_registered': true, 'profile_complete': false},
    });
    expect(flags.isNewlyRegistered, isTrue);
    expect(flags.profileComplete, isFalse);
    expect(
      () => AccountFlags.fromJson({
        'data': {'profile_complete': true}
      }),
      throwsA(isA<ServerFailure>()),
    );
    expect(
      () => AccountFlags.fromJson({
        'data': {'is_newly_registered': 'false', 'profile_complete': true},
      }),
      throwsA(isA<ServerFailure>()),
    );
  });

  test('initial-password gate derives from the published /v1/me payload', () {
    final needsPassword = AccountFlags.fromJson({
      'data': {
        'id': 7,
        'email': 'student@example.com',
        'status': 'active',
        'password_changed_at': null,
      },
    });
    expect(needsPassword.isNewlyRegistered, isTrue);
    expect(needsPassword.profileComplete, isTrue);

    final ready = AccountFlags.fromJson({
      'data': {
        'id': 7,
        'email': 'student@example.com',
        'status': 'active',
        'password_changed_at': '2026-11-04T10:00:00Z',
      },
    });
    expect(ready.isNewlyRegistered, isFalse);
    expect(ready.profileComplete, isTrue);
  });
}
