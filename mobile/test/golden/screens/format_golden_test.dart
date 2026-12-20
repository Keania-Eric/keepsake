import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/models/cover_design.dart';
import 'package:keepsake/features/format/format_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/figma_draft.dart';
import '../../helpers/screen.dart';

/// 08: Linen Hardcover, Espresso.
void main() {
  testWidgets('08_format_and_cover_details', (tester) async {
    await pumpScreen(
      tester,
      const FormatScreen(),
      books: await figmaDraftRepo(
        tester,
        edit: (b) => b.copyWith(
          cover: b.cover.copyWith(
            template: CoverTemplate.linen,
            shade: CoverShade.espresso,
          ),
        ),
      ),
      reduceMotion: true,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/08_format_and_cover_details.png'),
    );
  });
}
