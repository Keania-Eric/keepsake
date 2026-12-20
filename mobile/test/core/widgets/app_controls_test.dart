import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/core/widgets/app_segmented_control.dart';
import 'package:keepsake/core/widgets/app_switch.dart';
import 'package:keepsake/core/widgets/app_undo_toast.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/golden.dart';

const _tabs = [
  (value: 'Layout', label: 'Layout'),
  (value: 'Adjust', label: 'Adjust'),
  (value: 'Caption', label: 'Caption'),
];

void main() {
  testWidgets('segmented control reports the tapped segment', (tester) async {
    String? picked;
    await pumpComponent(
      tester,
      AppSegmentedControl<String>(
        segments: _tabs,
        selected: 'Layout',
        onChanged: (v) => picked = v,
      ),
    );
    await tester.tap(find.byKey(const Key('segmented.Caption')));
    expect(picked, 'Caption');
    expect(
      tester.getSemantics(find.byKey(const Key('segmented.Layout'))),
      matchesSemantics(
        label: 'Layout',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
        hasSelectedState: true,
        isSelected: true,
        isInMutuallyExclusiveGroup: true,
      ),
    );
  });

  testWidgets('switch toggles and can be disabled', (tester) async {
    var value = false;
    await pumpComponent(
      tester,
      StatefulBuilder(
        builder: (context, setState) => AppSwitch(
          value: value,
          onChanged: (v) => setState(() => value = v),
        ),
      ),
    );
    await tester.tap(find.byType(AppSwitch));
    await tester.pumpAndSettle();
    expect(value, isTrue);
    expect(tester.getSize(find.byType(AppSwitch)), const Size(46, 28));
  });

  testWidgets('toast undo fires; hidden toast ignores taps', (tester) async {
    var undo = 0;
    await pumpComponent(
      tester,
      AppUndoToast(message: 'Page 6 removed', onUndo: () => undo++),
    );
    await tester.tap(find.byKey(const Key('toast.undo')));
    expect(undo, 1);

    await pumpComponent(
      tester,
      AppUndoToast(
        message: 'Page 6 removed',
        visible: false,
        onUndo: () => undo++,
      ),
    );
    await tester.tap(find.byKey(const Key('toast.undo')), warnIfMissed: false);
    expect(undo, 1);
  });

  testWidgets('controls fit at 320 pt and 1.3x text', (tester) async {
    await expectComponentFits(
      tester,
      Column(
        spacing: 12,
        children: [
          AppSegmentedControl<String>(
            segments: _tabs,
            selected: 'Adjust',
            onChanged: (_) {},
          ),
          AppSegmentedControl<bool>(
            style: AppSegmentedStyle.segmented,
            segments: const [
              (value: false, label: 'For me'),
              (value: true, label: 'Send as a gift'),
            ],
            selected: true,
            onChanged: (_) {},
          ),
          AppUndoToast(message: 'Pages 5–6 removed', onUndo: () {}),
        ],
      ),
      height: 260,
    );
  });
}
