import '../models/photo.dart';
import 'mock_data.dart';

/// The user's photo library, newest first.
abstract interface class PhotoRepository {
  Future<List<Photo>> recent();
}

class MockPhotoRepository implements PhotoRepository {
  MockPhotoRepository({this.delay = Duration.zero});

  final Duration delay;

  @override
  Future<List<Photo>> recent() async {
    await Future<void>.delayed(delay);
    return MockData.library;
  }
}
