import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../data/models/book.dart';
import '../preview_view_model.dart';
import 'leaf_view.dart';

/// The PageFlipper (11): one leaf a turn by swipe or tap (right half
/// forward, left half back), a caption, and a dot per leaf.
class FlipBook extends StatefulWidget {
  const FlipBook({super.key, required this.vm, required this.book});

  final PreviewViewModel vm;
  final Book book;

  @override
  State<FlipBook> createState() => _FlipBookState();
}

class _FlipBookState extends State<FlipBook> {
  late final _controller = PageController(initialPage: widget.vm.index);

  static const _captionGap = AppSpacing.s16 + 3;
  static const _dotsGap = AppSpacing.s24 + 1;

  @override
  void initState() {
    super.initState();
    widget.vm.addListener(_follow);
  }

  @override
  void dispose() {
    widget.vm.removeListener(_follow);
    _controller.dispose();
    super.dispose();
  }

  // "Cover" in the nav jumps back; follow the model when it moves.
  void _follow() {
    if (!_controller.hasClients) return;
    final page = _controller.page?.round();
    if (page != null && page != widget.vm.index) {
      _turnTo(widget.vm.index);
    }
  }

  void _turnTo(int i) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      _controller.jumpToPage(i);
    } else {
      _controller.animateToPage(
        i,
        duration: AppMotion.pageTurn,
        curve: AppMotion.pageTurnCurve,
      );
    }
  }

  String _caption(Leaf leaf) => switch (leaf) {
    FrontCover() => 'Tap or swipe to open the book',
    Endpaper() => 'Endpaper · half-title',
    SpreadLeaf(:final spread) => 'Pages ${spread.number}–${spread.number + 1}',
    Colophon() => 'Colophon',
    BackCover() => 'Back cover · tap to close',
  };

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final leaves = vm.leaves;
    final colors = context.colors;
    if (leaves.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) => GestureDetector(
              key: const Key('preview.book'),
              behavior: HitTestBehavior.opaque,
              onTapUp: (d) {
                final back =
                    d.localPosition.dx < c.maxWidth / 2 && vm.index > 0;
                final next = back
                    ? vm.index - 1
                    : (vm.index + 1) % leaves.length;
                vm.show(next);
              },
              child: PageView.builder(
                controller: _controller,
                itemCount: leaves.length,
                onPageChanged: vm.show,
                itemBuilder: (context, i) =>
                    LeafView(leaf: leaves[i], book: widget.book),
              ),
            ),
          ),
        ),
        const SizedBox(height: _captionGap),
        Text(
          _caption(leaves[vm.index]),
          key: const Key('preview.caption'),
          style: context.text.bodyXs.copyWith(color: colors.textFaint),
        ),
        const SizedBox(height: _dotsGap),
        _Dots(count: leaves.length, index: vm.index),
      ],
    );
  }
}

/// One per leaf: current is a 10×8 ink bar, the rest 6×8 stone.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  static const _height = 8.0;
  static const _width = 6.0;
  static const _current = 10.0;
  static const _gap = 6.0;
  static const _radius = 2.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      label: 'Leaf ${index + 1} of $count',
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          key: const Key('preview.dots'),
          mainAxisSize: MainAxisSize.min,
          spacing: _gap,
          children: [
            for (var i = 0; i < count; i++)
              AnimatedContainer(
                duration: AppMotion.control,
                width: i == index ? _current : _width,
                height: _height,
                decoration: BoxDecoration(
                  color: i == index ? colors.ink : colors.tilePlaceholder,
                  borderRadius: BorderRadius.circular(_radius),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
