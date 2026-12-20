import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/features/dev/gallery_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/golden.dart';

/// Whole component gallery on one tall 390 pt page, for review without a
/// device (copied to design/review/gallery.png).
void main() {
  testWidgets('gallery', (tester) async {
    await pumpGolden(
      tester,
      const GalleryScreen(),
      size: const Size(390, 3900),
    );
    await expectLater(
      find.byType(GalleryScreen),
      matchesGoldenFile('goldens/gallery.png'),
    );
  });
}
