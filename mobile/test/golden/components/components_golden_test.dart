import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/core/theme/app_colors.dart';
import 'package:keepsake/core/utils/assets.dart';
import 'package:keepsake/core/widgets/app_button.dart';
import 'package:keepsake/core/widgets/app_nav_bar.dart';
import 'package:keepsake/core/widgets/app_pill_button.dart';
import 'package:keepsake/core/widgets/app_segmented_control.dart';
import 'package:keepsake/core/widgets/app_undo_toast.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/golden.dart';

void main() {
  const c = AppColors.light;
  void noop() {}

  testWidgets('button_primary', (t) async {
    await componentGolden(
      t,
      'button_primary',
      AppButton(label: 'Start a new book', onPressed: noop),
      size: const Size(342, 56),
      background: c.surfacePaper,
    );
  });

  testWidgets('button_secondary', (t) async {
    await componentGolden(
      t,
      'button_secondary',
      AppButton(
        label: 'Continue',
        variant: AppButtonVariant.secondary,
        onPressed: noop,
      ),
      size: const Size(342, 54),
      background: c.surfaceSheet,
    );
  });

  testWidgets('button_light', (t) async {
    await componentGolden(
      t,
      'button_light',
      AppButton(
        label: 'Continue with Google',
        variant: AppButtonVariant.light,
        size: AppButtonSize.compact,
        icon: AppIcons.google,
        tintIcon: false,
        onPressed: noop,
      ),
      size: const Size(342, 52),
      background: c.surfaceSheet,
    );
  });

  testWidgets('button_disabled', (t) async {
    await componentGolden(
      t,
      'button_disabled',
      const AppButton(
        label: 'Send code',
        size: AppButtonSize.compact,
        onPressed: null,
      ),
      size: const Size(342, 52),
      background: c.surfaceSheet,
    );
  });

  testWidgets('pill_button', (t) async {
    await componentGolden(
      t,
      'pill_button',
      Align(
        alignment: Alignment.centerLeft,
        child: AppPillButton(
          label: 'Gift a book',
          icon: AppIcons.gift,
          onPressed: noop,
        ),
      ),
      size: const Size(118, 36),
      background: c.surfacePaper,
    );
  });

  testWidgets('nav_bar', (t) async {
    await componentGolden(
      t,
      'nav_bar',
      AppNavBar(
        title: 'Your book',
        onLeading: noop,
        trailing: AppNavIconAction(
          icon: AppIcons.more,
          semanticLabel: 'More',
          onTap: noop,
        ),
      ),
      size: const Size(390, 44),
      left: 0,
      background: c.surfacePaper,
    );
  });

  testWidgets('tabs', (t) async {
    await componentGolden(
      t,
      'tabs',
      AppSegmentedControl<String>(
        segments: const [
          (value: 'Layout', label: 'Layout'),
          (value: 'Adjust', label: 'Adjust'),
          (value: 'Caption', label: 'Caption'),
        ],
        selected: 'Layout',
        onChanged: (_) {},
      ),
      size: const Size(344, 44),
      background: c.surfaceSheet,
    );
  });

  testWidgets('segmented', (t) async {
    await componentGolden(
      t,
      'segmented',
      AppSegmentedControl<bool>(
        style: AppSegmentedStyle.segmented,
        segments: const [
          (value: false, label: 'For me'),
          (value: true, label: 'Send as a gift'),
        ],
        selected: true,
        onChanged: (_) {},
      ),
      size: const Size(358, 38),
      background: c.surfacePaper,
    );
  });

  testWidgets('undo_toast', (t) async {
    await componentGolden(
      t,
      'undo_toast',
      AppUndoToast(message: 'Page 6 removed', onUndo: noop),
      size: const Size(358, 48),
      background: c.surfacePaper,
    );
  });
}
