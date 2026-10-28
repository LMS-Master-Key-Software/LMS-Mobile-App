import 'package:cources/src/features/auth/domain/entities/user.dart';

/// Data-layer user DTO. Maps to/from the domain [AppUser] entity.
class UserModel {
  const UserModel({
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
  final bool? emailVerified;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final source = switch (json) {
      {'data': final Map<String, dynamic> data, 'user': _} => data,
      {'user': final Map<String, dynamic> user} => user,
      {'data': final Map<String, dynamic> data} => data,
      _ => json,
    };

    return UserModel(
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

  factory UserModel.fromEntity(AppUser user) => UserModel(
        id: user.id,
        email: user.email,
        name: user.name,
        photoUrl: user.photoUrl,
        emailVerified: user.emailVerified,
      );

  AppUser toEntity() => AppUser(
        id: id,
        email: email,
        name: name,
        photoUrl: photoUrl,
        emailVerified: emailVerified,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'email': email,
        'name': name,
        'photoUrl': photoUrl,
        'emailVerified': emailVerified,
      };
}
