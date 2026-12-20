import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/core/theme/app_motion.dart';
import 'package:keepsake/core/utils/assets.dart';
import 'package:keepsake/core/widgets/app_button.dart';
import 'package:keepsake/core/widgets/app_pill_button.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/golden.dart';

void main() {
  testWidgets('primary button calls onPressed and is a semantic button', (
    tester,
  ) async {
    var taps = 0;
    await pumpComponent(
      tester,
      AppButton(label: 'Start a new book', onPressed: () => taps++),
    );
    await tester.tap(find.text('Start a new book'));
    expect(taps, 1);
    expect(
      tester.getSemantics(find.byType(AppButton)),
      matchesSemantics(
        label: 'Start a new book',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
  });

  testWidgets('button is 56 high regular and 52 compact', (tester) async {
    await pumpComponent(
      tester,
      Column(
        children: [
          AppButton(key: const Key('r'), label: 'A', onPressed: () {}),
          AppButton(
            key: const Key('c'),
            label: 'B',
            size: AppButtonSize.compact,
            onPressed: () {},
          ),
        ],
      ),
    );
    expect(tester.getSize(find.byKey(const Key('r'))).height, 56);
    expect(tester.getSize(find.byKey(const Key('c'))).height, 52);
  });

  testWidgets('disabled button ignores taps', (tester) async {
    await pumpComponent(
      tester,
      const AppButton(label: 'Send code', onPressed: null),
    );
    await tester.tap(find.text('Send code'), warnIfMissed: false);
    expect(
      tester.getSemantics(find.byType(AppButton)),
      matchesSemantics(
        label: 'Send code',
        isButton: true,
        hasEnabledState: true,
      ),
    );
  });

  testWidgets('press scales to 0.97', (tester) async {
    await pumpComponent(tester, AppButton(label: 'Go', onPressed: () {}));
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Go')),
    );
    await tester.pumpAndSettle();
    final scale = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
    expect(scale.scale, AppMotion.pressScale);
    await gesture.up();
  });

  testWidgets('pill button taps', (tester) async {
    var taps = 0;
    await pumpComponent(
      tester,
      AppPillButton(
        label: 'Gift a book',
        icon: AppIcons.gift,
        onPressed: () => taps++,
      ),
    );
    await tester.tap(find.text('Gift a book'));
    expect(taps, 1);
    expect(tester.getSize(find.byType(AppPillButton)).height, 36);
  });

  testWidgets('buttons fit at 320 pt and 1.3x text', (tester) async {
    await expectComponentFits(
      tester,
      Column(
        spacing: 12,
        children: [
          AppButton(label: 'Looks perfect, continue', onPressed: () {}),
          AppButton(
            label: 'Continue with Google',
            variant: AppButtonVariant.light,
            size: AppButtonSize.compact,
            icon: AppIcons.gift,
            onPressed: () {},
          ),
          AppPillButton(
            label: 'Gift a book',
            icon: AppIcons.gift,
            onPressed: () {},
          ),
        ],
      ),
      height: 260,
    );
  });
}
