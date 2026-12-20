import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_page.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/app_pressable.dart';
import '../../../data/models/book.dart';
import '../../tour/tour_layer.dart';
import '../pages_view_model.dart';
import 'spread_thumb.dart';

/// The spread grid (10): chapter headers, two spreads a row, page numbers
/// under each, "+ Add 2 pages" after the last. Long-press drags a spread.
class PagesGrid extends StatelessWidget {
  const PagesGrid({
    super.key,
    required this.vm,
    required this.book,
    required this.onOpen,
    required this.onDrag,
    required this.onMove,
    this.bottomInset = 0,
  });

  final PagesViewModel vm;
  final Book book;
  final ValueChanged<int> onOpen;

  /// Spread index while one is lifted, null when dropped.
  final ValueChanged<int?> onDrag;

  /// Finger position (global) while a spread is lifted.
  final ValueChanged<Offset> onMove;
  final double bottomInset;

  static const columnGap = 15.0;
  static const _rowGap = AppSpacing.s12;
  static const _labelGap = 7.0;
  static const _headerGap = AppSpacing.s8;
  static const _sectionGap = AppSpacing.s16;
  static const _top = AppSpacing.s6;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final spreads = vm.spreads;
    // Sections: runs of spreads under one header.
    final sections = <(String, List<int>)>[];
    for (var i = 0; i < spreads.length; i++) {
      final h = vm.sectionAt(i);
      if (h != null || sections.isEmpty) sections.add((h ?? '', []));
      sections.last.$2.add(i);
    }
    Widget cell(int? i, double w) {
      if (i == null) return SizedBox(width: w);
      if (i < 0) {
        return SizedBox(
          width: w,
          child: _AddTile(enabled: vm.canAdd, onTap: vm.addPages),
        );
      }
      return SizedBox(
        width: w,
        child: _Tile(
          index: i,
          vm: vm,
          book: book,
          onOpen: onOpen,
          onDrag: onDrag,
          onMove: onMove,
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, c) {
        final w = (c.maxWidth - AppSpacing.s16 * 2 - columnGap) / 2;
        return ListView(
          key: const Key('pages.grid'),
          padding: EdgeInsets.fromLTRB(
            AppSpacing.s16,
            _top,
            AppSpacing.s16,
            AppSpacing.s24 + bottomInset,
          ),
          children: [
            for (final (si, (header, items)) in sections.indexed) ...[
              if (si > 0) const SizedBox(height: _sectionGap - _rowGap),
              if (header.isNotEmpty) ...[
                Text(
                  header,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.eyebrow.copyWith(color: colors.textFaint),
                ),
                const SizedBox(height: _headerGap),
              ],
              for (final row in _rows([
                ...items,
                if (si == sections.length - 1) -1,
              ])) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    cell(row.$1, w),
                    const SizedBox(width: columnGap),
                    cell(row.$2, w),
                  ],
                ),
                const SizedBox(height: _rowGap),
              ],
            ],
          ],
        );
      },
    );
  }

  static Iterable<(int, int?)> _rows(List<int> items) sync* {
    for (var k = 0; k < items.length; k += 2) {
      yield (items[k], k + 1 < items.length ? items[k + 1] : null);
    }
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.index,
    required this.vm,
    required this.book,
    required this.onOpen,
    required this.onDrag,
    required this.onMove,
  });

  final int index;
  final PagesViewModel vm;
  final Book book;
  final ValueChanged<int> onOpen;
  final ValueChanged<int?> onDrag;
  final ValueChanged<Offset> onMove;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final s = vm.spreads[index];
    final thumb = SpreadThumb(spread: s, book: book);
    final label = Padding(
      padding: const EdgeInsets.only(top: PagesGrid._labelGap),
      child: Text(
        '${s.number}–${s.number + 1}',
        style: context.text.caption.copyWith(color: colors.textFaint),
      ),
    );
    final tile = AppPressable(
      key: Key('pages.spread.$index'),
      onTap: () => onOpen(index),
      semanticLabel: 'Pages ${s.number} to ${s.number + 1}',
      child: thumb,
    );
    final draggable = !vm.canMove(index)
        ? tile
        : LongPressDraggable<int>(
            data: index,
            onDragStarted: () => onDrag(index),
            onDragEnd: (_) => onDrag(null),
            // The screen draws the lifted spread (DragGhost) under the bin.
            feedback: const SizedBox.shrink(),
            onDragUpdate: (d) => onMove(d.globalPosition),
            childWhenDragging: AspectRatio(
              aspectRatio: 2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: colors.lineStrong),
                ),
              ),
            ),
            child: tile,
          );
    return DragTarget<int>(
      onWillAcceptWithDetails: (d) => d.data != index && vm.canMove(d.data),
      onAcceptWithDetails: (d) => vm.move(d.data, index),
      builder: (context, over, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedOpacity(
            duration: AppMotion.press,
            opacity: over.isEmpty ? 1 : AppPage.dimOpacity,
            // T3 spotlights the first row's second spread.
            child: index == _tourSpread
                ? TourTarget(
                    id: 'pages.spread',
                    advanceOnTap: false,
                    child: draggable,
                  )
                : draggable,
          ),
          label,
        ],
      ),
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.enabled, required this.onTap});

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppPressable(
      key: const Key('pages.add'),
      onTap: enabled ? onTap : null,
      child: AspectRatio(
        aspectRatio: 2,
        child: CustomPaint(
          painter: _Dashed(colors.lineDashed),
          child: Center(
            child: Text(
              '+ Add 2 pages',
              style: context.text.bodyM.copyWith(
                color: enabled ? colors.textSecondary : colors.textDisabled,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 1 pt outline, 2 on 1 off, 4 pt corners.
class _Dashed extends CustomPainter {
  _Dashed(this.color);

  final Color color;

  static const _dash = 2.0;
  static const _gap = 1.0;
  static const _radius = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.5),
          const Radius.circular(_radius),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += _dash + _gap) {
        canvas.drawPath(m.extractPath(d, d + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Dashed old) => old.color != color;
}

const _tourSpread = 1;
