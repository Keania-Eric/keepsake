import 'dart:math';

import 'package:flutter/services.dart';
import 'package:photo_manager/photo_manager.dart';

import '../models/photo.dart';
import 'photo_source.dart';

/// The phone's photo library (iOS and Android) through photo_manager.
/// Photos are referenced as `device:<id>`; see core/utils/photo_image.dart.
class DevicePhotoSource implements PhotoSource {
  static const prefix = 'device:';

  /// The picker shows this many of the newest photos.
  static const limit = 2000;

  static const _permission = PermissionRequestOption(
    androidPermission: AndroidPermission(
      type: RequestType.image,
      mediaLocation: true,
    ),
  );

  @override
  Future<List<Photo>> recent() async {
    final state = await PhotoManager.requestPermissionExtend(
      requestOption: _permission,
    );
    if (!state.hasAccess) throw const PhotoAccessDenied();

    final albums = await PhotoManager.getAssetPathList(
      onlyAll: true,
      type: RequestType.image,
      filterOption: FilterOptionGroup(
        orders: [const OrderOption()], // newest first, by date taken
      ),
    );
    if (albums.isEmpty) return const [];
    final all = albums.first;
    final count = await all.assetCountAsync;
    final assets = await all.getAssetListRange(
      start: 0,
      end: min(count, limit),
    );
    return [for (final a in assets) _photo(a)];
  }

  @override
  Future<Photo?> find(String id) async {
    final state = await PhotoManager.getPermissionState(
      requestOption: _permission,
    );
    if (!state.hasAccess) return null;
    final asset = await AssetEntity.fromId(id);
    return asset == null ? null : _photo(asset);
  }

  static Photo _photo(AssetEntity a) => Photo(
    id: a.id,
    asset: '$prefix${a.id}',
    takenAt: a.createDateTime,
    width: a.orientatedWidth,
    height: a.orientatedHeight,
    // Android reports 0, 0 when it doesn't know.
    lat: a.latitude == 0 && a.longitude == 0 ? null : a.latitude,
    lng: a.latitude == 0 && a.longitude == 0 ? null : a.longitude,
  );

  /// The original when it's a JPEG or PNG; anything else (HEIC, WebP,
  /// RAW…) is sent as a full-size JPEG, because the server crops each photo
  /// for print and can't read HEIC.
  @override
  Future<(Uint8List, String)> original(Photo photo) async {
    final asset = await AssetEntity.fromId(photo.id);
    if (asset == null) throw StateError('Photo ${photo.id} is gone');
    final type = switch (await asset.mimeTypeAsync) {
      'image/jpeg' || 'image/jpg' => 'image/jpeg',
      'image/png' => 'image/png',
      _ => null,
    };
    if (type != null) {
      if (await asset.originBytes case final bytes?) return (bytes, type);
    }
    final jpeg = await asset.thumbnailDataWithSize(
      ThumbnailSize(asset.orientatedWidth, asset.orientatedHeight),
      quality: 95,
    );
    if (jpeg == null) throw StateError('Photo ${photo.id} can’t be read');
    return (jpeg, 'image/jpeg');
  }
}
