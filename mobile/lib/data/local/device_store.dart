import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Small things the app remembers on this phone between launches: the
/// checkout forms, the tour answer and where each draft was left. Signing
/// out clears them.
abstract interface class DeviceStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> clear();
}

/// Keychain (iOS) / Keystore-backed (Android): the forms hold addresses
/// and phone numbers.
class SecureDeviceStore implements DeviceStore {
  SecureDeviceStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;
  static const _prefix = 'keepsake.device.';

  @override
  Future<String?> read(String key) => _storage.read(key: '$_prefix$key');

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: '$_prefix$key', value: value);

  @override
  Future<void> clear() async {
    final all = await _storage.readAll();
    for (final key in all.keys.where((k) => k.startsWith(_prefix))) {
      await _storage.delete(key: key);
    }
  }
}

/// For tests, and builds without an account.
class MemoryDeviceStore implements DeviceStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> clear() async => values.clear();
}
