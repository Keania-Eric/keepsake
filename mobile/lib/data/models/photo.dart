import 'package:flutter/foundation.dart';

/// A photo from the user's library. Mock photos are bundled assets.
@immutable
class Photo {
  const Photo({required this.id, required this.asset});

  final String id;

  /// Asset path; a real library would hand back a platform URI instead.
  final String asset;

  @override
  bool operator ==(Object other) => other is Photo && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
