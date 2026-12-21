import 'package:flutter/foundation.dart';

import '../../core/utils/formatters.dart';
import '../api/api_client.dart';
import '../api/session_store.dart';
import '../models/user.dart';
import 'auth_repository.dart';

/// [AuthRepository] against the backend (openapi/paths/auth.yaml).
class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository({
    required this._api,
    required this._store,
    String? deviceName,
  }) : _device = deviceName ?? 'Keepsake on ${defaultTargetPlatform.name}';

  final ApiClient _api;
  final SessionStore _store;
  final String _device;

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
    // Needs the native Apple/Google SDKs to get an ID token
    // (POST auth/social/{provider}); not added yet.
    throw AuthFailure(
      '${provider.label} sign-in isn’t ready yet. '
      'Use your phone number or email.',
    );
  }

  @override
  Future<void> signOut() async {
    final token = _session?.token;
    await _clear();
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
