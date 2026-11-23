import '../../utils/failure.dart';
import 'api_dto.dart';

class LoginRequest {
  const LoginRequest({required this.email, required this.password});

  final String email;
  final String password;

  bool get isValid => email.trim().isNotEmpty && password.isNotEmpty;

  Map<String, Object?> toJson() => {
        'email': email.trim(),
        'password': password,
      };
}

class ChangeInitialPasswordRequest {
  const ChangeInitialPasswordRequest({
    required this.currentPassword,
    required this.password,
    String? passwordConfirmation,
  }) : passwordConfirmation = passwordConfirmation ?? password;

  final String currentPassword;
  final String password;
  final String passwordConfirmation;

  bool get isValid => currentPassword.isNotEmpty && password.isNotEmpty;

  Map<String, Object?> toJson() => {
        'current_password': currentPassword,
        'password': password,
        'password_confirmation': passwordConfirmation,
      };
}

/// Account state reported by `POST /v1/auth/login` and `GET /v1/me`.
///
/// `suspended` and `otherDevice` are terminal for the sign-in attempt: the
/// token is dropped and the candidate is sent to a dedicated screen.
enum AccountStatus {
  active,
  pending,
  suspended,
  otherDevice,
  unknown;

  static AccountStatus parse(String? value) =>
      switch (value?.trim().toLowerCase().replaceAll(RegExp(r'[\s-]+'), '_')) {
        'active' || 'approved' || 'enabled' => AccountStatus.active,
        'pending' ||
        'pending_password' ||
        'password_change_required' ||
        'newly_registered' =>
          AccountStatus.pending,
        'suspended' ||
        'blocked' ||
        'disabled' ||
        'banned' =>
          AccountStatus.suspended,
        'other_device' ||
        'device_conflict' ||
        'device_reset_required' ||
        'bound_to_other_device' =>
          AccountStatus.otherDevice,
        _ => AccountStatus.unknown,
      };

  /// The sign-in cannot continue and the token must be discarded.
  bool get isTerminal =>
      this == AccountStatus.suspended || this == AccountStatus.otherDevice;
}

/// `candidate_profile` on `GET /v1/me` — the candidate's location.
///
/// These three values are the entire writable surface of `PATCH /v1/me`; see
/// [UpdateProfileLocationRequest].
class CandidateLocationDto {
  const CandidateLocationDto({
    required this.id,
    this.address,
    this.city,
    this.country,
  });

  final String id;
  final String? address;
  final String? city;
  final String? country;

  /// True when the server holds no location at all, so a screen can invite
  /// the candidate to add one instead of rendering three blank rows.
  bool get isEmpty => address == null && city == null && country == null;

  factory CandidateLocationDto.fromJson(Object? body) {
    final json = apiObject(body);
    return CandidateLocationDto(
      id: UserDto._requiredId(json['id']),
      address: UserDto._optionalString(json, 'address'),
      city: UserDto._optionalString(json, 'city'),
      country: UserDto._optionalString(json, 'country'),
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'address': address,
        'city': city,
        'country': country,
      };
}

/// One field of a `PATCH` body.
///
/// `PATCH /v1/me` distinguishes an **omitted** key (leave the stored value
/// alone) from an explicit **null** (clear it). A plain `String?` cannot
/// express both, so each field is wrapped.
sealed class PatchField<T> {
  const PatchField();

  /// Leave the server's value untouched: the key is not sent at all.
  const factory PatchField.unchanged() = PatchUnchanged<T>;

  /// Send the key. A `null` [value] clears the stored value.
  const factory PatchField.set(T? value) = PatchSet<T>;
}

final class PatchUnchanged<T> extends PatchField<T> {
  const PatchUnchanged();
}

final class PatchSet<T> extends PatchField<T> {
  const PatchSet(this.value);

  final T? value;
}

/// Body for `PATCH /v1/me`.
///
/// The endpoint accepts **only** `address`, `city` and `country`. `email` and
/// `phone` are read-only and are never sent — [toJson] cannot emit them.
class UpdateProfileLocationRequest {
  const UpdateProfileLocationRequest({
    this.address = const PatchField.unchanged(),
    this.city = const PatchField.unchanged(),
    this.country = const PatchField.unchanged(),
  });

  /// Sends all three, mapping a blank string to `null` so clearing a field in
  /// the editor clears it on the server. This is what the edit screen uses:
  /// its inputs are pre-filled from the server, so every field is deliberate.
  factory UpdateProfileLocationRequest.replaceAll({
    required String? address,
    required String? city,
    required String? country,
  }) {
    String? clean(String? value) {
      final text = value?.trim();
      return text == null || text.isEmpty ? null : text;
    }

    return UpdateProfileLocationRequest(
      address: PatchField.set(clean(address)),
      city: PatchField.set(clean(city)),
      country: PatchField.set(clean(country)),
    );
  }

  final PatchField<String> address;
  final PatchField<String> city;
  final PatchField<String> country;

  /// Only the fields explicitly set. An unchanged field contributes no key.
  Map<String, Object?> toJson() => {
        for (final (key, field) in [
          ('address', address),
          ('city', city),
          ('country', country),
        ])
          if (field case PatchSet<String>(:final value)) key: value,
      };

  /// True when nothing would be sent, so the caller can skip the request
  /// rather than issue an empty `PATCH`.
  bool get isEmpty => toJson().isEmpty;
}

class UserDto {
  const UserDto({
    required this.id,
    required this.name,
    required this.email,
    required this.status,
    this.phone,
    this.passwordChangedAt,
    this.candidateProfile,
  });

  final String id;
  final String name;
  final String email;
  final String? phone;
  final String status;
  final DateTime? passwordChangedAt;

  /// `null` when the account has no `candidate_profile` row yet.
  final CandidateLocationDto? candidateProfile;

  bool get hasChangedInitialPassword => passwordChangedAt != null;

  /// [status] parsed into the enum the account gates switch on.
  AccountStatus get accountStatus => AccountStatus.parse(status);

  factory UserDto.fromJson(Object? body) {
    final json = apiData(body);
    final id = _requiredId(json['id']);
    final name = _requiredString(json, 'name');
    final email = _requiredString(json, 'email');
    final status = _requiredString(json, 'status');
    final phone = _optionalString(json, 'phone');
    final passwordChangedAt = _optionalDate(json, 'password_changed_at');
    final profile = json['candidate_profile'];
    return UserDto(
      id: id,
      name: name,
      email: email,
      status: status,
      phone: phone,
      passwordChangedAt: passwordChangedAt,
      candidateProfile:
          profile == null ? null : CandidateLocationDto.fromJson(profile),
    );
  }

  UserDto withLocation(CandidateLocationDto? location) => UserDto(
        id: id,
        name: name,
        email: email,
        status: status,
        phone: phone,
        passwordChangedAt: passwordChangedAt,
        candidateProfile: location,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'status': status,
        'password_changed_at': passwordChangedAt?.toIso8601String(),
        'candidate_profile': candidateProfile?.toJson(),
      };

  static String _requiredId(Object? value) {
    if (value is int && value >= 0) return '$value';
    if (value is String && value.trim().isNotEmpty) return value.trim();
    throw const ServerFailure('Invalid user response: missing identifier.');
  }

  static String _requiredString(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is! String || value.trim().isEmpty) {
      throw ServerFailure('Invalid user response: missing "$key".');
    }
    return value.trim();
  }

  static String? _optionalString(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value == null) return null;
    if (value is! String) {
      throw ServerFailure('Invalid user response: "$key" must be a string.');
    }
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static DateTime? _optionalDate(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value == null) return null;
    final parsed = value is String ? DateTime.tryParse(value.trim()) : null;
    if (parsed == null) {
      throw ServerFailure('Invalid user response: "$key" is not a timestamp.');
    }
    return parsed;
  }
}

class AuthSessionDto {
  const AuthSessionDto({
    required this.token,
    required this.user,
    this.status = AccountStatus.unknown,
    this.requiresPasswordChange = false,
  });

  final String token;
  final Map<String, dynamic> user;

  /// Account state the backend reported with the login response.
  final AccountStatus status;

  /// True when the admin-issued password must be replaced before anything
  /// else works. The token returned alongside it is short-lived and is only
  /// good for `POST /v1/auth/initial-password`.
  final bool requiresPasswordChange;

  UserDto? get profile {
    try {
      return UserDto.fromJson(user);
    } on Failure {
      return null;
    }
  }

  /// Reads the login envelope. `password_change_required` may sit at the
  /// root, inside `data`, or inside the user record; `password_changed_at`
  /// being null is the documented fallback signal.
  static bool readPasswordChangeRequired(
    Object? body,
    Map<String, dynamic> user,
  ) {
    bool? flagIn(Object? container) {
      if (container is! Map) return null;
      for (final key in const [
        'password_change_required',
        'passwordChangeRequired',
        'requires_password_change',
        'must_change_password',
      ]) {
        final value = container[key];
        if (value is bool) return value;
        if (value is num) return value != 0;
        if (value is String) {
          final text = value.trim().toLowerCase();
          if (text == 'true' || text == '1') return true;
          if (text == 'false' || text == '0') return false;
        }
      }
      return null;
    }

    final root = body is Map ? body : null;
    final data = root?['data'];
    final explicit = flagIn(root) ?? flagIn(data) ?? flagIn(user);
    if (explicit != null) return explicit;

    // Documented fallback: a never-changed password means the initial one.
    if (user.containsKey('password_changed_at')) {
      final value = user['password_changed_at'];
      return value == null || '$value'.trim().isEmpty;
    }
    return false;
  }

  /// Reads the account status from the user record or the envelope root.
  static AccountStatus readStatus(Object? body, Map<String, dynamic> user) {
    String? statusIn(Object? container) {
      if (container is! Map) return null;
      final value = container['status'] ?? container['account_status'];
      return value is String ? value : null;
    }

    final root = body is Map ? body : null;
    final raw = statusIn(user) ?? statusIn(root?['data']) ?? statusIn(root);
    return AccountStatus.parse(raw);
  }
}
