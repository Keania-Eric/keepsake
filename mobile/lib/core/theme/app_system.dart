import 'package:material_ui/material_ui.dart';

import 'app_typography.dart';

/// Figma "System/*" values: the OS photo picker (03) as drawn in Figma.
/// Kept apart from the brand tokens because they imitate iOS, not Keepsake.
abstract final class AppSystem {
  // Colours.
  static const blue = Color(0xFF2F7CF6);
  static const label = Color(0xFF1C1C1C);
  static const disabled = Color(0x4D3C3C43);
  static const backdrop = Color(0xFFE9E7E2);
  static const sheet = Color(0xFFFFFFFF);
  static const segmentTrack = Color(0xFFEEEEEF);
  static const segmentThumb = Color(0xFFFFFFFF);
  static const badgeRing = Color(0xFFFFFFFF);
  static const badgeEmpty = Color(0x1F000000);
  static const tileLoading = Color(0xFFE5E5EA);

  // Type: DM Sans standing in for SF Pro.
  static final body = AppTypography.dmSans(16, 22.4, color: label);
  static final headline = AppTypography.dmSans(
    16,
    22.4,
    weight: 600,
    color: label,
  );
  static final segment = AppTypography.dmSans(
    13,
    18.2,
    weight: 500,
    color: label,
  );
  static final badge = AppTypography.dmSans(
    11,
    13.2,
    weight: 600,
    color: badgeRing,
  );

  // Geometry.
  static const sheetRadius = 12.0;
  static const sheetTopGap = 7.0;

  /// 44 pt bar placed so its text sits 20 pt below the sheet top.
  static const barTop = 9.0;
  static const barSide = 16.0;
  static const segmentGap = 13.0;
  static const segmentHeight = 32.0;
  static const segmentInset = 2.0;
  static const segmentRadius = 9.0;
  static const segmentThumbRadius = 7.0;
  static const gridTop = 10.0;
  static const gridGap = 2.0;
  static const gridColumns = 4;
  static const badgeSize = 22.0;
  static const badgeInset = 4.0;

  // Effects.
  static const sheetShadow = [
    BoxShadow(color: Color(0x0A000000), offset: Offset(0, -1)),
  ];
  static const thumbShadow = [
    BoxShadow(color: Color(0x0A000000), offset: Offset(0, 3), blurRadius: 1),
    BoxShadow(color: Color(0x1F000000), offset: Offset(0, 3), blurRadius: 8),
  ];
}
