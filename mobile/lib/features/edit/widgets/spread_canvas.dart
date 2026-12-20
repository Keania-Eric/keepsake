import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_page.dart';
import '../../../data/models/book.dart';
import '../../../data/models/spread.dart';
import '../../tour/tour_controller.dart';
import '../edit_view_model.dart';
import 'crop_overlay.dart';
import 'page_canvas.dart';

/// The open spread on 09: swipe between spreads; tap a photo or a page to
/// select it. In Adjust, the selected photo shows in the crop frame.
class SpreadPager extends StatefulWidget {
  const SpreadPager({super.key, required this.vm, required this.onEmpty});

  final EditViewModel vm;

  /// An empty "+" slot was tapped.
  final ValueChanged<int> onEmpty;

  @override
  State<SpreadPager> createState() => _SpreadPagerState();
}

class _SpreadPagerState extends State<SpreadPager> {
  late final _controller = PageController(initialPage: widget.vm.index);

  @override
  void didUpdateWidget(SpreadPager old) {
    super.didUpdateWidget(old);
    final i = widget.vm.index;
    if (_controller.hasClients && _controller.page?.round() != i) {
      _controller.jumpToPage(i);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final book = vm.book;
    if (book == null) return const SizedBox.shrink();
    return PageView.builder(
      key: const Key('edit.spreads'),
      controller: _controller,
      clipBehavior: Clip.none,
      physics: vm.tab == EditTab.adjust
          ? const NeverScrollableScrollPhysics()
          : null,
      itemCount: vm.spreads.length,
      onPageChanged: (i) {
        vm.show(i);
        context.read<TourController>().reached('edit.pager');
      },
      itemBuilder: (context, i) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppPage.spreadMargin),
          child: SpreadCanvas(
            spread: vm.spreads[i],
            book: book,
            selection: i == vm.index ? vm.selection : null,
            cropping: i == vm.index && vm.tab == EditTab.adjust,
            current: i == vm.index,
            vm: vm,
            onEmpty: widget.onEmpty,
          ),
        ),
      ),
    );
  }
}

class SpreadCanvas extends StatelessWidget {
  const SpreadCanvas({
    super.key,
    required this.spread,
    required this.book,
    required this.selection,
    required this.cropping,
    this.current = false,
    required this.vm,
    required this.onEmpty,
  });

  final Spread spread;
  final Book book;
  final EditSelection? selection;
  final bool cropping;

  /// The spread on screen (the pager's neighbours aren't).
  final bool current;
  final EditViewModel vm;
  final ValueChanged<int> onEmpty;

  @override
  Widget build(BuildContext context) {
    final sel = selection;
    final multiSel =
        sel?.slot != null && spread.page(sel?.left ?? false).slots.length > 1;
    Widget pageAt(bool left) {
      final page = spread.page(left);
      final mine = sel != null && sel.left == left;
      final otherHasPhotos = page.slots.isNotEmpty;
      return PageCanvas(
        page: page,
        book: book,
        isLeft: left,
        selectedSlot: mine ? sel.slot : null,
        veiled:
            sel != null &&
            !mine &&
            ((multiSel && otherHasPhotos) || (cropping && otherHasPhotos)),
        hideSlot: mine && cropping ? sel.slot : null,
        // T2 step 1: the open spread's right-hand photo.
        tourPhoto: current && !left,
        markCaption:
            current &&
            vm.tab == EditTab.caption &&
            (sel == null || sel.left == left),
        onTourPhoto: () => vm.setTab(EditTab.adjust),
        onSlot: (i) => vm.selectSlot(left, i),
        onEmpty: (i) {
          vm.selectSlot(left, i);
          onEmpty(i);
        },
        onPage: () => vm.selectPage(left),
      );
    }

    return AspectRatio(
      aspectRatio: AppPage.spread.aspectRatio,
      child: LayoutBuilder(
        builder: (context, c) {
          final k = c.maxWidth / AppPage.spread.width;
          final slot = sel?.slot;
          final rects = slot == null
              ? const <Rect>[]
              : PageCanvas.slotsFor(spread.page(sel?.left ?? false).layout);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    boxShadow: AppPage.spreadShadow,
                  ),
                  child: Row(
                    children: [
                      Expanded(child: pageAt(true)),
                      Expanded(child: pageAt(false)),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: (c.maxWidth - AppPage.gutterWidth * k) / 2,
                top: 0,
                bottom: 0,
                width: AppPage.gutterWidth * k,
                child: const IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: AppPage.gutter,
                        stops: AppPage.gutterStops,
                      ),
                    ),
                  ),
                ),
              ),
              if (cropping &&
                  sel != null &&
                  slot != null &&
                  slot < rects.length)
                if (vm.photo case final photo?)
                  CropOverlay(
                    photo: photo,
                    slot:
                        (rects.length == 1
                                ? Offset.zero & AppPage.size
                                : rects[slot])
                            .shift(Offset(sel.left ? 0 : AppPage.size.width, 0))
                            .scale(k),
                    onPan: (d) => vm.pan(d.dx, d.dy),
                    onZoom: vm.setZoom,
                  ),
            ],
          );
        },
      ),
    );
  }
}

extension on Rect {
  Rect scale(double k) =>
      Rect.fromLTWH(left * k, top * k, width * k, height * k);
}
