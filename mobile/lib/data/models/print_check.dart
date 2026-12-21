import 'package:flutter/foundation.dart';

/// One spread in the chapter strip (06): two photos, flagged if one may
/// print soft.
@immutable
class StripSpread {
  const StripSpread({
    required this.left,
    required this.right,
    this.flagged = false,
  });

  final String left;
  final String right;
  final bool flagged;
}

/// How ready a draft is to print (06 score card and checklist).
@immutable
class PrintCheck {
  const PrintCheck({
    required this.score,
    required this.photoCount,
    required this.pageCount,
    required this.chapterCount,
    required this.blurryCount,
    this.emptySlots = 0,
    required this.needsSpineText,
    required this.spreads,
  });

  /// 0–100.
  final int score;
  final int photoCount;
  final int pageCount;
  final int chapterCount;

  /// Photos too small to print sharp.
  final int blurryCount;

  /// Photo frames with no photo; the book can't be ordered until they're
  /// filled or their pages removed.
  final int emptySlots;
  final bool needsSpineText;

  /// One spread per chapter.
  final List<StripSpread> spreads;

  int get fixesLeft =>
      (blurryCount > 0 ? 1 : 0) +
      (emptySlots > 0 ? 1 : 0) +
      (needsSpineText ? 1 : 0);
}
