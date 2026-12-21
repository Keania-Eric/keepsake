import '../models/photo.dart';
import 'mock_data.dart';

/// The user's photo library, newest first, and uploads of picked photos.
abstract interface class PhotoRepository {
  Future<List<Photo>> recent();

  /// The library photo with [id], or null when this device doesn't have it
  /// (picked on another phone) or can't read the library.
  Future<Photo?> find(String id);

  /// Sends [photo]'s original to the user's account (background, from 03's
  /// Add). [serverId] is the id the server gave it in the new draft.
  Future<void> upload(Photo photo, {required String serverId});
}

class MockPhotoRepository implements PhotoRepository {
  MockPhotoRepository({this.delay = Duration.zero});

  final Duration delay;

  @override
  Future<List<Photo>> recent() async {
    await Future<void>.delayed(delay);
    return MockData.library;
  }

  @override
  Future<Photo?> find(String id) async {
    for (final p in MockData.library) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Nothing to send: mock photos are bundled assets.
  @override
  Future<void> upload(Photo photo, {required String serverId}) async {}
}
