import 'dart:math';

import 'package:flutter/foundation.dart';

import '../utils/utils.dart';
import 'secure_storage_service.dart';

abstract interface class InstallationSecretStorage {
  Future<String?> readSecret();

  Future<void> writeSecret(String value);
}

class _SecureInstallationSecretStorage implements InstallationSecretStorage {
  const _SecureInstallationSecretStorage();

  @override
  Future<String?> readSecret() async {
    final result = await SecureStorageService.instance
        .read(InstallationSecretService.storageKey);
    return result.fold(
      (failure) => throw StateError(
          'Installation secret could not be read: ${failure.message}'),
      (value) => value,
    );
  }

  @override
  Future<void> writeSecret(String value) async {
    final result = await SecureStorageService.instance
        .write(InstallationSecretService.storageKey, value);
    result.fold(
      (failure) => throw StateError(
          'Installation secret could not be persisted: ${failure.message}'),
      (_) {},
    );
  }
}

/// Generates and persists one installation-scoped secret.
///
/// The value is 64 lowercase hexadecimal characters, is stored only through
/// [SecureStorageService], and is reused for the lifetime of the installation.
class InstallationSecretService {
  InstallationSecretService._({InstallationSecretStorage? storage})
      : _storage = storage ?? const _SecureInstallationSecretStorage();

  static final InstallationSecretService instance =
      InstallationSecretService._();

  @visibleForTesting
  factory InstallationSecretService.withStorage(
    InstallationSecretStorage storage,
  ) =>
      InstallationSecretService._(storage: storage);

  static const String storageKey = 'auth.installation_secret';
  static const String headerName = 'X-Installation-Secret';

  static final RegExp _secretPattern = RegExp(r'^[a-f0-9]{64}$');

  final InstallationSecretStorage _storage;
  String? _cached;
  Future<String>? _pending;

  Future<String> getSecret() {
    final cached = _cached;
    if (cached != null) return Future.value(cached);
    return _pending ??= _loadOrCreate().whenComplete(() => _pending = null);
  }

  Future<String> _loadOrCreate() async {
    final existing = (await _storage.readSecret())?.trim();
    if (existing != null && isValid(existing)) {
      _cached = existing;
      return existing;
    }

    final secret = _generate();
    await _storage.writeSecret(secret);
    _cached = secret;
    AppLogger.info('Installation secret created', category: LogCategory.app);
    return secret;
  }

  static bool isValid(String value) => _secretPattern.hasMatch(value);

  static String _generate() {
    final random = Random.secure();
    return List<String>.generate(
      32,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }
}
