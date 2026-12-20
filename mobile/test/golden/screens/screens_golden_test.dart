import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/features/home/home_screen.dart';
import 'package:keepsake/features/picker/picker_screen.dart';
import 'package:keepsake/features/welcome/welcome_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/screen.dart';

/// One golden per screen state at the Figma frame (390×844, iPhone insets).
/// Compare with `design/screens/<slug>.png` via `tool/visual_diff.py`.
void main() {
  for (final (name, screen) in <(String, Widget)>[
    ('01_welcome', const WelcomeScreen()),
    ('02_home_your_shelf', const HomeScreen(clock: fixedClock)),
    (
      '02a_quick_tour_prompt',
      PickerScreen(initialSelection: MockData.figmaSelection()),
    ),
    (
      '03_pick_photos',
      PickerScreen(
        showTourPrompt: false,
        initialSelection: MockData.figmaSelection(),
      ),
    ),
  ]) {
    testWidgets(name, (tester) async {
      await pumpScreen(tester, screen);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/$name.png'),
      );
    });
  }
}
