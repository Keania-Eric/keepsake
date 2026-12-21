import 'package:http/http.dart' as http;

import '../api/api_client.dart';
import '../models/photo.dart';
import '../photos/photo_source.dart';
import 'photo_repository.dart';

/// The library comes from a [PhotoSource] (the phone's photos, or the
/// bundled demo ones on web). Uploads go through the photos API
/// (openapi/paths/photos.yaml): a signed storage URL, the bytes straight to
/// storage, then a confirm.
class HttpPhotoRepository implements PhotoRepository {
  HttpPhotoRepository({
    required this._api,
    required this._token,
    required this._source,
    http.Client? client,
  }) : _http = client ?? http.Client();

  final ApiClient _api;
  final Future<String?> Function() _token;
  final PhotoSource _source;
  final http.Client _http;

  @override
  Future<List<Photo>> recent() => _source.recent();

  @override
  Future<Photo?> find(String id) => _source.find(id);

  @override
  Future<void> upload(Photo photo, {required String serverId}) async {
    final (bytes, type) = await _source.original(photo);
    final token = await _token();
    final Map<String, dynamic>? target;
    try {
      target = await _api.post(
        'photos/$serverId/upload',
        body: {'content_type': type, 'bytes': bytes.length},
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
}
