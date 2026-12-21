import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:photo_manager/photo_manager.dart';

/// A library photo, decoded from photo_manager's thumbnail at [width]
/// pixels wide (aspect kept).
@immutable
class DevicePhotoImage extends ImageProvider<DevicePhotoImage> {
  const DevicePhotoImage(this.id, {this.width = defaultWidth});

  /// Wide enough for a full-bleed page on a 3× phone.
  static const defaultWidth = 1440;

  final String id;
  final int width;

  @override
  Future<DevicePhotoImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    DevicePhotoImage key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(_load(decode));

  Future<ImageInfo> _load(ImageDecoderCallback decode) async {
    final asset = await AssetEntity.fromId(id);
    if (asset == null) throw StateError('Photo $id is gone');
    final w = asset.orientatedWidth, h = asset.orientatedHeight;
    final size = w > 0 && h > 0 && width < w
        ? ThumbnailSize(width, (width * h / w).round())
        : ThumbnailSize(w, h);
    final bytes = await asset.thumbnailDataWithSize(size, quality: 90);
    if (bytes == null) throw StateError('Photo $id can’t be read');
    final codec = await decode(await ui.ImmutableBuffer.fromUint8List(bytes));
    final frame = await codec.getNextFrame();
    return ImageInfo(image: frame.image);
  }

  @override
  bool operator ==(Object other) =>
      other is DevicePhotoImage && other.id == id && other.width == width;

  @override
  int get hashCode => Object.hash(id, width);
}
