import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../data/photos/device_photo_image.dart';
import '../../data/photos/device_photo_source.dart';

/// The image for a photo reference (`Photo.asset`): a bundled asset, a
/// library photo (`device:<id>`), or a signed URL for a photo picked on
/// another phone. [width] decodes smaller, in physical pixels.
ImageProvider photoImage(String ref, {int? width}) {
  if (ref.startsWith(DevicePhotoSource.prefix)) {
    final id = ref.substring(DevicePhotoSource.prefix.length);
    return width == null
        ? DevicePhotoImage(id)
        : DevicePhotoImage(id, width: width);
  }
  final ImageProvider image = switch (ref) {
    '' => MemoryImage(_blank), // not uploaded yet, from another phone
    _ when ref.startsWith('http') => NetworkImage(ref),
    _ => AssetImage(ref),
  };
  return width == null ? image : ResizeImage(image, width: width);
}

/// A 1×1 transparent GIF.
final _blank = Uint8List.fromList([
  0x47, 0x49, 0x46, 0x38, 0x39, 0x61, 1, 0, 1, 0, 0x80, 0, 0, 0, 0, 0, //
  0xFF, 0xFF, 0xFF, 0x21, 0xF9, 4, 1, 0, 0, 0, 0, 0x2C, 0, 0, 0, 0, //
  1, 0, 1, 0, 0, 2, 2, 0x44, 1, 0, 0x3B,
]);
