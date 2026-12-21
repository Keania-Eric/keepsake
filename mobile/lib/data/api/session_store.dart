import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The signed-in session kept between launches: the bearer token plus the
/// last known account, so a signed-in user stays signed in offline.
typedef StoredSession = ({String token, Map<String, dynamic> user});

abstract interface class SessionStore {
  Future<StoredSession?> read();
  Future<void> write(StoredSession session);
  Future<void> clear();
}

/// Keychain (iOS) / Keystore-backed (Android) storage.
class SecureSessionStore implements SessionStore {
  SecureSessionStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;
  static const _key = 'keepsake.session';

  @override
  Future<StoredSession?> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return null;
    try {
      if (jsonDecode(raw) case {
        'token': final String token,
        'user': final Map<String, dynamic> user,
      }) {
        return (token: token, user: user);
      }
    } on FormatException {
      // Unreadable: treat as signed out.
    }
    return null;
  }

  @override
  Future<void> write(StoredSession session) => _storage.write(
    key: _key,
    value: jsonEncode({'token': session.token, 'user': session.user}),
  );

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

/// For tests.
class MemorySessionStore implements SessionStore {
  MemorySessionStore([this.session]);

  StoredSession? session;

  @override
  Future<StoredSession?> read() async => session;

  @override
  Future<void> write(StoredSession s) async => session = s;

  @override
  Future<void> clear() async => session = null;
}
