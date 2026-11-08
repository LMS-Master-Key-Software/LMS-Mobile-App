import 'package:cources/src/services/installation_secret_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryStorage implements InstallationSecretStorage {
  _MemoryStorage([this.value]);

  String? value;
  int writes = 0;

  @override
  Future<String?> readSecret() async => value;

  @override
  Future<void> writeSecret(String value) async {
    writes++;
    this.value = value;
  }
}

void main() {
  test('generates one 64-character lowercase hexadecimal secret', () async {
    final storage = _MemoryStorage();
    final service = InstallationSecretService.withStorage(storage);

    final secret = await service.getSecret();

    expect(secret, matches(RegExp(r'^[a-f0-9]{64}$')));
    expect(storage.value, secret);
    expect(storage.writes, 1);
  });

  test('reuses the stored secret without generating another one', () async {
    const stored =
        '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';
    final storage = _MemoryStorage(stored);
    final service = InstallationSecretService.withStorage(storage);

    expect(await service.getSecret(), stored);
    expect(await service.getSecret(), stored);
    expect(storage.writes, 0);
  });

  test('replaces an invalid stored value with a valid secret', () async {
    final storage = _MemoryStorage('not-a-valid-secret');
    final service = InstallationSecretService.withStorage(storage);

    final secret = await service.getSecret();

    expect(InstallationSecretService.isValid(secret), isTrue);
    expect(secret, isNot('not-a-valid-secret'));
    expect(storage.writes, 1);
  });

  test('concurrent reads create only one secret', () async {
    final storage = _MemoryStorage();
    final service = InstallationSecretService.withStorage(storage);

    final values = await Future.wait([
      service.getSecret(),
      service.getSecret(),
      service.getSecret(),
    ]);

    expect(values.toSet(), hasLength(1));
    expect(storage.writes, 1);
  });
}
