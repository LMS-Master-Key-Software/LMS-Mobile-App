import 'dart:math';

import 'package:flutter/foundation.dart';

import '../utils/utils.dart';
import 'secure_storage_service.dart';

/// Stable, app-generated installation identity used for server-side
/// single-device enforcement.
///
/// This is an identifier only — it is not proof of identity and cannot replace
/// server authorization. The backend must bind and validate it per account.
class DeviceIdentityService {
  DeviceIdentityService._();
  static final DeviceIdentityService instance = DeviceIdentityService._();

  static const String storageKey = 'auth.install_id';
  static const String headerName = 'X-Device-Id';
  static const String platformHeaderName = 'X-Device-Platform';

  String? _cached;
  Future<String>? _pending;

  Future<String?> getInstallId() {
    if (_cached != null) return Future.value(_cached);
    return _pending ??= _loadOrCreate().whenComplete(() => _pending = null);
  }

  Future<String> _loadOrCreate() async {
    final stored = await SecureStorageService.instance.read(storageKey);
    final existing = stored.fold(
      (failure) => throw StateError(
          'Secure device identity could not be read: ${failure.message}'),
      (value) => value?.trim(),
    );
    if (existing != null && RegExp(r'^[a-f0-9]{64}$').hasMatch(existing)) {
      _cached = existing;
      return existing;
    }

    final random = Random.secure();
    final id = List<String>.generate(
      32,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final saved = await SecureStorageService.instance.write(storageKey, id);
    saved.fold(
      (failure) => throw StateError(
          'Secure device identity could not be persisted: ${failure.message}'),
      (_) =>
          AppLogger.info('Device identity created', category: LogCategory.app),
    );
    _cached = id;
    return id;
  }

  String get platform {
    if (kIsWeb) return 'web';
    return defaultTargetPlatform.name;
  }
}
