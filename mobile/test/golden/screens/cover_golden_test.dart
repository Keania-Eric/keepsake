import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/models/cover_design.dart';
import 'package:keepsake/features/cover/cover_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/figma_draft.dart';
import '../../helpers/screen.dart';

/// 07 on Petal; 07b / 07c on Photo wrap in each mode.
void main() {
  for (final (name, screen) in [
    ('07_pick_a_cover_petal', const CoverScreen(initial: CoverTemplate.petal)),
    (
      '07b_photo_wrap_full_photo',
      const CoverScreen(
        initial: CoverTemplate.photoWrap,
        initialMode: PhotoWrapMode.fullPhoto,
      ),
    ),
    (
      '07c_photo_wrap_photo_above_title',
      const CoverScreen(
        initial: CoverTemplate.photoWrap,
        initialMode: PhotoWrapMode.aboveTitle,
      ),
    ),
  ]) {
    testWidgets(name, (tester) async {
      await pumpScreen(
        tester,
        screen,
        books: await figmaDraftRepo(tester),
        reduceMotion: true,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/$name.png'),
      );
    });
  }
}
