import 'package:flutter/foundation.dart';

/// A photo from the user's library. Mock photos are bundled assets.
@immutable
class Photo {
  const Photo({
    required this.id,
    required this.asset,
    this.takenAt,
    this.width = 0,
    this.height = 0,
  });

  final String id;

  /// Asset path; a real library would hand back a platform URI instead.
  final String asset;

  /// When the camera took it, in the camera's own time zone. The server
  /// builds chapters, title ideas and the print check from these.
  final DateTime? takenAt;

  /// The original's pixel size (0 when unknown).
  final int width;
  final int height;

  @override
  bool operator ==(Object other) => other is Photo && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
