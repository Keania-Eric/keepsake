import 'package:material_ui/material_ui.dart';

import '../../theme/app_spacing.dart';
import '../../utils/context_ext.dart';
import '../app_pressable.dart';
import '../book/app_book_thumb.dart';
import 'app_progress.dart';

/// Draft card (02 Home): book thumbnail, "IN PROGRESS", title, meta line and
/// the print-ready bar. Tapping opens the draft.
class AppDraftCard extends StatelessWidget {
  const AppDraftCard({
    super.key,
    required this.title,
    required this.meta,
    required this.printReady,
    required this.shade,
    required this.onTap,
    this.photo,
    this.status = 'In progress',
  });

  final String title;

  /// e.g. "34 photos · 32 pages · edited 2h ago".
  final String meta;

  /// 0–1.
  final double printReady;
  final Color shade;
  final ImageProvider? photo;
  final String status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return AppPressable(
      key: const Key('draftCard'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s20,
          vertical: AppSpacing.s12,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s14,
          children: [
            AppBookThumb(shade: shade, photo: photo),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      status.toUpperCase(),
                      style: text.eyebrow.copyWith(color: colors.accent),
                    ),
                    // Figma (02): eyebrow 16, title 36, meta 70, bar 91.
                    const SizedBox(height: AppSpacing.s6),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleS,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    Text(
                      meta,
                      style: text.label.copyWith(color: colors.textSecondary),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.s8,
                      children: [
                        AppPrintReadyBar(value: printReady),
                        Text(
                          '${(printReady * 100).round()}% print-ready',
                          style: text.label,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
