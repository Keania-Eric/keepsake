import '../models/photo.dart';
import 'mock_data.dart';

/// The user's photo library, newest first, and uploads of picked photos.
abstract interface class PhotoRepository {
  Future<List<Photo>> recent();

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

  /// Nothing to send: mock photos are bundled assets.
  @override
  Future<void> upload(Photo photo, {required String serverId}) async {}
}
