import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/assets.dart';
import '../../core/utils/context_ext.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_nav_bar.dart';
import '../../core/widgets/app_pill_button.dart';
import '../../core/widgets/app_segmented_control.dart';
import '../../core/widgets/app_sheet.dart';
import '../../core/widgets/app_switch.dart';
import '../../core/widgets/app_undo_toast.dart';
import 'gallery_more.dart';

/// Debug-only component gallery (`/dev/gallery`) for side-by-side review
/// against the Design Guide.
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  String _tab = 'Layout';
  bool _gift = true;
  bool _ready = true;

  void _noop() {}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppNavBar(
              title: 'Components',
              onLeading: () => Navigator.maybePop(context),
              trailing: AppNavAction(label: 'Help', onTap: _noop),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.screenMargin),
                children: [
                  const GalleryLabel('Buttons'),
                  AppButton(label: 'Start a new book', onPressed: _noop),
                  const SizedBox(height: AppSpacing.s12),
                  const AppButton(label: 'Send code', onPressed: null),
                  const SizedBox(height: AppSpacing.s12),
                  AppButton(
                    label: 'Continue',
                    variant: AppButtonVariant.secondary,
                    onPressed: _noop,
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  AppButton(
                    label: 'Continue with Google',
                    variant: AppButtonVariant.light,
                    size: AppButtonSize.compact,
                    icon: AppIcons.google,
                    tintIcon: false,
                    onPressed: _noop,
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppPillButton(
                      label: 'Gift a book',
                      icon: AppIcons.gift,
                      onPressed: _noop,
                    ),
                  ),
                  const GalleryLabel('Tabs and segmented'),
                  AppSegmentedControl<String>(
                    segments: const [
                      (value: 'Layout', label: 'Layout'),
                      (value: 'Adjust', label: 'Adjust'),
                      (value: 'Caption', label: 'Caption'),
                    ],
                    selected: _tab,
                    onChanged: (v) => setState(() => _tab = v),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  AppSegmentedControl<bool>(
                    style: AppSegmentedStyle.segmented,
                    segments: const [
                      (value: false, label: 'For me'),
                      (value: true, label: 'Send as a gift'),
                    ],
                    selected: _gift,
                    onChanged: (v) => setState(() => _gift = v),
                  ),
                  const GalleryLabel('Switch'),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppSwitch(
                      value: _ready,
                      onChanged: (v) => setState(() => _ready = v),
                    ),
                  ),
                  const GalleryLabel('Toast'),
                  AppUndoToast(message: 'Page 6 removed', onUndo: _noop),
                  const GalleryLabel('Sheet'),
                  AppButton(
                    label: 'Open sheet',
                    variant: AppButtonVariant.secondary,
                    onPressed: () => showAppSheet<void>(
                      context: context,
                      builder: (context) => const _SampleSheet(),
                    ),
                  ),
                  const GalleryMore(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SampleSheet extends StatelessWidget {
  const _SampleSheet();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s12,
      children: [
        Text('Leave the preview?', style: context.text.displayL),
        Text(
          'Your book is safe. Save it as a draft and pick up where you left '
          'off, or keep going.',
          style: context.text.bodyM.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        AppButton(
          label: 'Save as draft',
          onPressed: () => Navigator.pop(context),
        ),
        AppButton(
          label: 'Continue',
          variant: AppButtonVariant.secondary,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
