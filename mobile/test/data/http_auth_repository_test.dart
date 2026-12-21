import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:keepsake/data/api/api_client.dart';
import 'package:keepsake/data/api/session_store.dart';
import 'package:keepsake/data/models/user.dart';
import 'package:keepsake/data/repositories/auth_repository.dart';
import 'package:keepsake/data/repositories/http_auth_repository.dart';

const _user = {
  'id': '01a295f3-9fa8-73db-b6c1-302704896ca6',
  'name': null,
  'contact': '+2348120001122',
  'contact_type': 'phone',
  'providers': <String>[],
};

http.Response _json(Object body, int status, [Map<String, String>? h]) =>
    http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json', ...?h},
    );

void main() {
  late List<http.Request> sent;
  late MemorySessionStore store;

  HttpAuthRepository repo(Future<http.Response> Function(http.Request) h) {
    sent = [];
    return HttpAuthRepository(
      api: ApiClient(
        baseUrl: 'http://api.test/api/v1',
        client: MockClient((r) {
          sent.add(r);
          return h(r);
        }),
      ),
      store: store,
      deviceName: 'Test phone',
    );
  }

  setUp(() => store = MemorySessionStore());

  test('verify signs in, stores the session and formats the contact', () async {
    final auth = repo(
      (r) async => _json({'token': 'kp_1', 'user': _user}, 200),
    );

    final user = await auth.verify(to: '+234 812 000 1122', code: '482913');

    expect(user.contact, '+234 812 000 1122');
    expect(user.name, isNull);
    expect(user.initials, '22');
    expect(store.session?.token, 'kp_1');
    expect(sent.single.url.toString(), 'http://api.test/api/v1/auth/verify');
    expect(jsonDecode(sent.single.body), {
      'to': '+234 812 000 1122',
      'code': '482913',
      'device_name': 'Test phone',
    });
    expect(await auth.currentUser(), isA<User>());
  });

  test('a wrong code throws the server’s field message', () async {
    final auth = repo(
      (r) async => _json({
        'message': 'That code didn’t match.',
        'errors': {
          'code': ['That code didn’t match.'],
        },
      }, 422),
    );

    expect(
      auth.verify(to: '+2348120001122', code: '000000'),
      throwsA(
        isA<AuthFailure>().having(
          (f) => f.message,
          'message',
          'That code didn’t match.',
        ),
      ),
    );
  });

  test('currentUser checks the stored token with /me', () async {
    store.session = (token: 'kp_1', user: _user);
    final auth = repo(
      (r) async => _json({..._user, 'name': 'Tolu Adeyemi'}, 200),
    );

    final user = await auth.currentUser();

    expect(user?.name, 'Tolu Adeyemi');
    expect(sent.single.headers['Authorization'], 'Bearer kp_1');
    await auth.currentUser();
    expect(sent, hasLength(1), reason: 'checked once per launch');
  });

  test('a revoked token signs out', () async {
    store.session = (token: 'kp_old', user: _user);
    final auth = repo((r) async => _json({'message': 'Unauthenticated.'}, 401));

    expect(await auth.currentUser(), isNull);
    expect(store.session, isNull);
  });

  test('offline keeps the cached account', () async {
    store.session = (token: 'kp_1', user: _user);
    final auth = repo((r) async => throw http.ClientException('no network'));

    expect((await auth.currentUser())?.contact, '+234 812 000 1122');
  });

  test('sendCode surfaces rate limits and offline errors', () async {
    final limited = repo(
      (r) async => _json(
        {'message': 'Too many attempts. Try again in 30 seconds.'},
        429,
        {'retry-after': '30'},
      ),
    );
    expect(
      limited.sendCode('+2348120001122'),
      throwsA(
        isA<AuthFailure>().having(
          (f) => f.message,
          'message',
          contains('Try again'),
        ),
      ),
    );

    final offline = repo((r) async => throw http.ClientException('down'));
    expect(
      offline.sendCode('+2348120001122'),
      throwsA(
        isA<AuthFailure>().having(
          (f) => f.message,
          'message',
          ApiClient.offline,
        ),
      ),
    );
  });

  test(
    'signOut forgets the session even if the server is unreachable',
    () async {
      store.session = (token: 'kp_1', user: _user);
      final auth = repo((r) async {
        if (r.url.path.endsWith('/me')) return _json(_user, 200);
        throw http.ClientException('down');
      });
      await auth.currentUser();

      await auth.signOut();

      expect(store.session, isNull);
      expect(await auth.currentUser(), isNull);
      expect(sent.last.url.path, '/api/v1/auth/logout');
    },
  );

  test('Apple and Google say they aren’t ready yet', () async {
    final auth = repo((r) async => _json({}, 500));
    expect(auth.connect(SignInProvider.apple), throwsA(isA<AuthFailure>()));
    expect(sent, isEmpty);
  });
}
