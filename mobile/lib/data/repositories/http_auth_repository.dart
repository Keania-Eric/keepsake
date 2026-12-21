import 'package:flutter/foundation.dart';

import '../../core/utils/formatters.dart';
import '../api/api_client.dart';
import '../api/session_store.dart';
import '../api/social_sign_in.dart';
import '../local/device_store.dart';
import '../models/user.dart';
import 'auth_repository.dart';

/// [AuthRepository] against the backend (openapi/paths/auth.yaml).
class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository({
    required this._api,
    required this._store,
    required this._social,
    String? deviceName,
    DeviceStore? remembered,
  }) : _device = deviceName ?? 'Keepsake on ${defaultTargetPlatform.name}',
       _remembered = remembered ?? MemoryDeviceStore();

  final ApiClient _api;
  final SessionStore _store;
  final SocialSignIn _social;
  final String _device;

  /// What the app keeps on this phone for the account (DeviceStore);
  /// signing out forgets it, so the next person starts blank.
  final DeviceStore _remembered;

  StoredSession? _session;
  bool _loaded = false;

  @override
  Future<User?> currentUser() async {
    if (!_loaded) {
      _session = await _store.read();
      _loaded = true;
      await _refresh();
    }
    return switch (_session) {
      final s? => _user(s.user),
      null => null,
    };
  }

  /// The signed-in device's bearer token, for the other API repositories.
  Future<String?> token() async {
    await currentUser();
    return _session?.token;
  }

  /// Checks the stored token once per launch. Offline keeps the cached
  /// account; a revoked token signs out.
  Future<void> _refresh() async {
    final s = _session;
    if (s == null) return;
    try {
      final user = await _api.get('me', token: s.token);
      if (user != null) await _save((token: s.token, user: user));
    } on ApiException catch (e) {
      if (e.isUnauthorized) await _clear();
    }
  }

  @override
  Future<void> sendCode(String to) =>
      _guard(() => _api.post('auth/codes', body: {'to': to}));

  @override
  Future<User> verify({required String to, required String code}) =>
      _signIn('auth/verify', {'to': to, 'code': code});

  @override
  Future<User> connect(SignInProvider provider) async {
    final c = await _social.signIn(provider);
    return _signIn('auth/social/${provider.name}', {
      'id_token': c.idToken,
      'nonce': ?c.nonce,
      'name': ?c.name,
    });
  }

  @override
  Future<User> updateName(String name) async {
    await currentUser();
    final s = _session;
    if (s == null) throw const AuthFailure('You’re signed out.');
    final user = await _guard(
      () => _api.patch('me', body: {'name': name.trim()}, token: s.token),
    );
    if (user == null) {
      throw const AuthFailure('Something went wrong. Try again.');
    }
    await _save((token: s.token, user: user));
    return _user(user);
  }

  @override
  Future<void> signOut() async {
    final token = _session?.token;
    await _clear();
    await _remembered.clear();
    await _social.signOut();
    if (token == null) return;
    try {
      await _api.post('auth/logout', token: token);
    } on ApiException {
      // Signed out on this device either way; the token expires unused.
    }
  }

  Future<User> _signIn(String path, Map<String, Object> body) async {
    final json = await _guard(
      () => _api.post(path, body: {...body, 'device_name': _device}),
    );
    if (json case {
      'token': final String token,
      'user': final Map<String, dynamic> user,
    }) {
      await _save((token: token, user: user));
      return _user(user);
    }
    throw const AuthFailure('Something went wrong. Try again.');
  }

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on ApiException catch (e) {
      throw AuthFailure(e.message);
    }
  }

  Future<void> _save(StoredSession s) async {
    _session = s;
    _loaded = true;
    await _store.write(s);
  }

  Future<void> _clear() async {
    _session = null;
    _loaded = true;
    await _store.clear();
  }

  static User _user(Map<String, dynamic> json) => User(
    name: json['name'] as String?,
    contact: Formatters.contact(json['contact'] as String? ?? ''),
  );
}
