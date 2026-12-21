import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// A failed call. [message] is safe to show: the server writes it for people.
class ApiException implements Exception {
  const ApiException(this.status, this.message, {this.retryAfter, this.body});

  /// The HTTP status, or 0 when the server couldn't be reached.
  final int status;
  final String message;
  final Duration? retryAfter;

  /// The error's JSON, for answers with more than a message (price_changed).
  final Map<String, dynamic>? body;

  bool get isUnauthorized => status == 401;
  bool get isOffline => status == 0;

  @override
  String toString() => 'ApiException($status, $message)';
}

/// JSON over HTTP against the contract in openapi/. Paths are relative to
/// [baseUrl], e.g. `auth/codes`.
class ApiClient {
  ApiClient({required String baseUrl, http.Client? client})
    : _base = Uri.parse(baseUrl.endsWith('/') ? baseUrl : '$baseUrl/'),
      _http = client ?? http.Client();

  final Uri _base;
  final http.Client _http;

  static const timeout = Duration(seconds: 15);
  static const offline = 'Can’t reach Keepsake. Check your connection.';

  Future<Map<String, dynamic>?> get(String path, {String? token}) =>
      _send('GET', path, token: token);

  Future<Map<String, dynamic>?> post(
    String path, {
    Object? body,
    String? token,
  }) => _send('POST', path, body: body, token: token);

  Future<Map<String, dynamic>?> put(
    String path, {
    Object? body,
    String? token,
  }) => _send('PUT', path, body: body, token: token);

  Future<Map<String, dynamic>?> patch(
    String path, {
    Object? body,
    String? token,
  }) => _send('PATCH', path, body: body, token: token);

  Future<Map<String, dynamic>?> delete(String path, {String? token}) =>
      _send('DELETE', path, token: token);

  Future<Map<String, dynamic>?> _send(
    String method,
    String path, {
    Object? body,
    String? token,
  }) async {
    final request = http.Request(method, _base.resolve(path))
      ..headers.addAll({
        'Accept': 'application/json',
        if (body != null) 'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      });
    if (body != null) request.body = jsonEncode(body);

    final http.Response res;
    try {
      res = await http.Response.fromStream(
        await _http.send(request).timeout(timeout),
      );
    } on TimeoutException {
      throw const ApiException(0, offline);
    } on http.ClientException {
      throw const ApiException(0, offline);
    }

    final json = res.body.isEmpty ? null : _decode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) return json;
    throw ApiException(
      res.statusCode,
      _message(json) ?? 'Something went wrong. Try again.',
      retryAfter: switch (int.tryParse(res.headers['retry-after'] ?? '')) {
        final s? => Duration(seconds: s),
        null => null,
      },
      body: json,
    );
  }

  Map<String, dynamic>? _decode(String body) {
    try {
      final v = jsonDecode(body);
      return v is Map<String, dynamic> ? v : null;
    } on FormatException {
      return null;
    }
  }

  /// A 422's first field error reads better than its summary
  /// ("… (and 1 more error)").
  String? _message(Map<String, dynamic>? json) {
    if (json?['errors'] case final Map<String, dynamic> errors) {
      for (final list in errors.values) {
        if (list case [final String first, ...]) return first;
      }
    }
    return switch (json?['message']) {
      final String m => m,
      _ => null,
    };
  }

  void close() => _http.close();
}
