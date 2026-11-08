import 'secure_storage_service.dart';

abstract interface class AuthTokenStorage {
  Future<String?> read();

  Future<void> save(String token);

  Future<void> clear();
}

/// Persists the backend session token outside the widget tree.
///
/// The API contract must return a bearer token (`token` / `access_token`).
/// No persistent cookie jar is configured, so cookie-only sessions are not
/// supported until a cookie manager is added explicitly.
class AuthTokenStore implements AuthTokenStorage {
  AuthTokenStore._();
  static final AuthTokenStore instance = AuthTokenStore._();

  static const String storageKey = 'auth.access_token';

  String? _cached;

  @override
  Future<String?> read() async {
    if (_cached != null) return _cached;
    final result = await SecureStorageService.instance.read(storageKey);
    return result.fold((_) => null, (token) {
      final value = token?.trim();
      if (value == null || value.isEmpty) return null;
      _cached = value;
      return value;
    });
  }

  @override
  Future<void> save(String token) async {
    final value = token.trim();
    if (value.isEmpty) return;
    _cached = value;
    await SecureStorageService.instance.write(storageKey, value);
  }

  @override
  Future<void> clear() async {
    _cached = null;
    await SecureStorageService.instance.delete(storageKey);
  }
}
