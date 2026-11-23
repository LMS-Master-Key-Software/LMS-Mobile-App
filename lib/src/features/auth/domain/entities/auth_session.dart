import 'package:equatable/equatable.dart';

import 'user.dart';

/// What a sign-in produced, beyond the user record.
///
/// Login is not only "who signed in" — it also decides *where the candidate
/// goes next*. Flattening it to [AppUser] loses that, which is why the
/// repository returns this instead.
///
/// Suspended and other-device accounts never reach here: they are terminal
/// failures raised before a token is kept.
class AuthSession extends Equatable {
  const AuthSession({
    required this.user,
    this.requiresPasswordChange = false,
  });

  final AppUser user;

  /// The admin-issued password must be replaced before anything else works.
  ///
  /// The stored token is short-lived and only authorises
  /// `POST /v1/auth/initial-password`. The candidate cannot bypass this.
  final bool requiresPasswordChange;

  @override
  List<Object?> get props => [user, requiresPasswordChange];
}
