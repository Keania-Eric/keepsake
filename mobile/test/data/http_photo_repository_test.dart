import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:keepsake/data/api/api_client.dart';
import 'package:keepsake/data/models/photo.dart';
import 'package:keepsake/data/photos/photo_source.dart';
import 'package:keepsake/data/repositories/http_photo_repository.dart';

class _Bundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(Uint8List.fromList([0xFF, 0xD8, 0xFF, 1, 2, 3]));
}

void main() {
  const photo = Photo(id: 'photo-1', asset: 'assets/images/photos/demo_01.jpg');
  const id = '01a29700-0000-7000-8000-000000000001';
  late List<http.Request> api;
  late List<http.Request> storage;

  HttpPhotoRepository repo({int storageStatus = 204}) {
    api = [];
    storage = [];
    http.Response json(Object body) => http.Response(
      jsonEncode(body),
      200,
      headers: {'content-type': 'application/json'},
    );
    return HttpPhotoRepository(
      api: ApiClient(
        baseUrl: 'http://api.test/v1',
        client: MockClient((r) async {
          api.add(r);
          return r.url.path.endsWith('/upload')
              ? json({
                  'url': 'http://storage.test/photos/$id.jpg?sig=abc',
                  'method': 'PUT',
                  'headers': {'Content-Type': 'image/jpeg'},
                  'expires_in': 900,
                })
              : json({'id': id, 'status': 'uploaded'});
        }),
      ),
      token: () async => 'kp_token',
      client: MockClient((r) async {
        storage.add(r);
        return http.Response('', storageStatus);
      }),
      source: BundledPhotoSource(bundle: _Bundle()),
    );
  }

  test('uploads straight to storage, then confirms', () async {
    await repo().upload(photo, serverId: id);

    expect(api.first.url.path, '/v1/photos/$id/upload');
    expect(jsonDecode(api.first.body), {
      'content_type': 'image/jpeg',
      'bytes': 6,
    });
    final put = storage.single;
    expect(put.method, 'PUT');
    expect(put.url.toString(), 'http://storage.test/photos/$id.jpg?sig=abc');
    expect(put.headers['Content-Type'], 'image/jpeg');
    expect(put.headers.containsKey('Authorization'), isFalse);
    expect(put.bodyBytes, [0xFF, 0xD8, 0xFF, 1, 2, 3]);
    expect(api.last.url.path, '/v1/photos/$id/uploaded');
    expect(api.last.headers['Authorization'], 'Bearer kp_token');
  });

  test('a refused upload is not confirmed', () async {
    final r = repo(storageStatus: 403);
    await expectLater(
      r.upload(photo, serverId: id),
      throwsA(isA<ApiException>().having((e) => e.status, 'status', 403)),
    );
    expect(api.length, 1);
  });

  test('an already uploaded photo is done', () async {
    final r = HttpPhotoRepository(
      api: ApiClient(
        baseUrl: 'http://api.test/v1',
        client: MockClient((_) async => http.Response('{"message":"x"}', 409)),
      ),
      token: () async => 'kp_token',
      client: MockClient((_) async => fail('nothing to send')),
      source: BundledPhotoSource(bundle: _Bundle()),
    );
    await r.upload(photo, serverId: id);
  });

  test('content types follow the file', () {
    expect(BundledPhotoSource.contentType('a/b.PNG'), 'image/png');
    expect(BundledPhotoSource.contentType('a/b.heic'), 'image/heic');
    expect(BundledPhotoSource.contentType('a/b.jpg'), 'image/jpeg');
  });
}
