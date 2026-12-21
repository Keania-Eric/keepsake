import 'package:flutter/services.dart';

import '../models/photo.dart';
import '../repositories/mock_data.dart';

/// Thrown when the user hasn't let Keepsake read their photos.
class PhotoAccessDenied implements Exception {
  const PhotoAccessDenied();
}

/// Where picked photos come from: the phone's library, or the bundled demo
/// photos (web, tests and the tour).
abstract interface class PhotoSource {
  /// Newest first. May ask for permission; throws [PhotoAccessDenied].
  Future<List<Photo>> recent();

  /// The photo with [id] on this device, without asking for permission.
  Future<Photo?> find(String id);

  /// The file to upload and its content type: image/jpeg or image/png, the
  /// types the server can crop for print (it still takes image/heic from
  /// older builds, but those photos are cropped by hand).
  Future<(Uint8List, String)> original(Photo photo);
}

class BundledPhotoSource implements PhotoSource {
  BundledPhotoSource({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  @override
  Future<List<Photo>> recent() async => MockData.library;

  @override
  Future<Photo?> find(String id) async {
    for (final p in MockData.library) {
      if (p.id == id) return p;
    }
    return null;
  }

  @override
  Future<(Uint8List, String)> original(Photo photo) async {
    final bytes = (await _bundle.load(photo.asset)).buffer.asUint8List();
    return (bytes, contentType(photo.asset));
  }

  static String contentType(String path) =>
      switch (path.split('.').last.toLowerCase()) {
        'png' => 'image/png',
        'heic' || 'heif' => 'image/heic',
        _ => 'image/jpeg',
      };
}
