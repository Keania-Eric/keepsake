import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/formatters.dart';
import '../pages_view_model.dart';

/// Page meter (10): 200 pt bar of pages used out of 60, and the extra-pair
/// price. Sits on the sheet surface with a hairline above.
class PagesFooter extends StatelessWidget {
  const PagesFooter({
    super.key,
    required this.pages,
    required this.pricePerPair,
  });

  final int pages;
  final int pricePerPair;

  static const _barWidth = 200.0;
  static const _barHeight = 3.0;
  static const _top = 19.0;
  static const _textGap = 11.0;
  static const _inset = AppSpacing.s24;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final t = (pages / PagesViewModel.maxPages).clamp(0.0, 1.0);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceSheet,
        border: Border(top: BorderSide(color: colors.lineSoft)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          _inset,
          _top,
          _inset,
          AppSpacing.s12 + bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              key: const Key('pages.meter'),
              width: _barWidth,
              height: _barHeight,
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: colors.meterTrack,
                borderRadius: BorderRadius.circular(_barHeight),
              ),
              child: FractionallySizedBox(
                widthFactor: t,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.ink,
                    borderRadius: BorderRadius.circular(_barHeight),
                  ),
                ),
              ),
            ),
            const SizedBox(height: _textGap),
            Text(
              '$pages of ${PagesViewModel.maxPages} pages · '
              '+${Formatters.naira(pricePerPair)} per extra pair',
              key: const Key('pages.count'),
              style: context.text.fieldLabel.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
