import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../api/api_client.dart';
import '../models/photo.dart';
import 'photo_repository.dart';

/// Uploads picked photos through the photos API (openapi/paths/photos.yaml):
/// a signed storage URL, the bytes straight to storage, then a confirm. The
/// library is still the bundled demo photos until photo-library support
/// lands (openapi README, Q3).
class HttpPhotoRepository implements PhotoRepository {
  HttpPhotoRepository({
    required this._api,
    required this._token,
    http.Client? client,
    AssetBundle? bundle,
  }) : _http = client ?? http.Client(),
       _bundle = bundle ?? rootBundle;

  final ApiClient _api;
  final Future<String?> Function() _token;
  final http.Client _http;
  final AssetBundle _bundle;

  final _library = MockPhotoRepository();

  @override
  Future<List<Photo>> recent() => _library.recent();

  @override
  Future<void> upload(Photo photo, {required String serverId}) async {
    final bytes = (await _bundle.load(photo.asset)).buffer.asUint8List();
    final token = await _token();
    final Map<String, dynamic>? target;
    try {
      target = await _api.post(
        'photos/$serverId/upload',
        body: {'content_type': contentType(photo.asset), 'bytes': bytes.length},
        token: token,
      );
    } on ApiException catch (e) {
      if (e.status == 409) return; // already uploaded
      rethrow;
    }
    if (target == null) throw const ApiException(0, ApiClient.offline);

    final request =
        http.Request(
            target['method'] as String,
            Uri.parse(target['url'] as String),
          )
          ..headers.addAll((target['headers'] as Map).cast<String, String>())
          ..bodyBytes = bytes;
    final sent = await _http.send(request).timeout(ApiClient.timeout);
    await sent.stream.drain<void>();
    if (sent.statusCode < 200 || sent.statusCode >= 300) {
      throw ApiException(sent.statusCode, 'The photo upload failed.');
    }

    await _api.post('photos/$serverId/uploaded', token: token);
  }

  static String contentType(String path) =>
      switch (path.split('.').last.toLowerCase()) {
        'png' => 'image/png',
        'heic' => 'image/heic',
        _ => 'image/jpeg',
      };
}
