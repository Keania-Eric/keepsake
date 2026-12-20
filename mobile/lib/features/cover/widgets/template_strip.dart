import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/app_pressable.dart';
import '../../../core/widgets/book/app_cover_book.dart';
import '../../../data/models/book.dart';
import '../../../data/models/cover_design.dart';

/// 07's thumbnail strip: tap a template to jump to it. The selected thumb
/// has an ink ring.
class TemplateStrip extends StatelessWidget {
  const TemplateStrip({
    super.key,
    required this.book,
    required this.design,
    required this.photo,
    required this.onTap,
  });

  final Book book;
  final CoverDesign design;
  final ImageProvider? photo;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: MediaQuery.sizeOf(context).width - AppSpacing.s16 * 2,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, t) in CoverTemplate.values.indexed) ...[
              if (i > 0) const SizedBox(width: AppSpacing.s6),
              _Thumb(
                key: Key('cover.thumb.${t.name}'),
                label: t.label,
                selected: t == design.template,
                onTap: () => onTap(i),
                child: AppCoverBook(
                  design: design.copyWith(template: t),
                  title: book.title,
                  subtitle: book.subtitle ?? '',
                  photo: photo,
                  width: _Thumb.bookWidth,
                  small: true,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  static const bookWidth = 48.0;
  static const ring = Size(64, 81);
  static const _ringWidth = 2.0;
  static const _bookTop = 7.0;
  static const _labelTop = 4.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return AppPressable(
      onTap: onTap,
      selected: selected,
      semanticLabel: '$label cover',
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: ring.width),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: ring.width,
              height: ring.height,
              alignment: Alignment.topCenter,
              padding: const EdgeInsets.only(top: _bookTop),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.thumb),
                border: Border.all(
                  color: selected
                      ? colors.ink
                      : colors.ink.withValues(alpha: 0),
                  width: _ringWidth,
                ),
              ),
              child: child,
            ),
            const SizedBox(height: _labelTop),
            Text(
              label,
              maxLines: 1,
              style: selected
                  ? AppTypography.weight(
                      text.micro,
                      500,
                    ).copyWith(color: colors.ink)
                  : text.micro.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
