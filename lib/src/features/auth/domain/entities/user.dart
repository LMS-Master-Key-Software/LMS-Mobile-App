import 'package:equatable/equatable.dart';

/// Domain user entity. Parsing belongs in factories / data mappers.
class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.email,
    this.name,
    this.photoUrl,
    this.emailVerified,
  });

  final String id;
  final String email;
  final String? name;
  final String? photoUrl;

  /// `null` means the backend did not expose verification state.
  ///
  /// Only an explicit `false` blocks verified-only screens. Production APIs
  /// must return this field; callers must not infer verification locally.
  final bool? emailVerified;

  factory AppUser.empty() => const AppUser(id: '', email: '');

  /// Null-safe JSON factory with map pattern matching.
  factory AppUser.fromJson(Map<String, dynamic> json) {
    final source = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : json;

    return AppUser(
      id: source['id']?.toString() ?? '',
      email: source['email']?.toString() ?? '',
      name: source['name']?.toString(),
      photoUrl:
          source['photoUrl']?.toString() ?? source['photo_url']?.toString(),
      emailVerified: _parseEmailVerified(source),
    );
  }

  static bool? _parseEmailVerified(Map<String, dynamic> source) {
    if (source.containsKey('email_verified_at')) {
      final value = source['email_verified_at'];
      return value != null && value.toString().isNotEmpty;
    }
    for (final key in const ['emailVerified', 'email_verified', 'verified']) {
      if (source[key] case final bool value) return value;
      if (source[key] case final num value) return value != 0;
    }
    return null;
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'email': email,
        'name': name,
        'photoUrl': photoUrl,
        'emailVerified': emailVerified,
      };

  bool get isEmpty => id.isEmpty;
  bool get isNotEmpty => id.isNotEmpty;

  /// Whether the backend explicitly reports an unverified address.
  bool get requiresEmailVerification => emailVerified == false;

  @override
  List<Object?> get props => [id, email, name, photoUrl, emailVerified];
}
