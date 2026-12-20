import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_book.dart';
import '../../../core/utils/assets.dart';
import 'book_page.dart';

/// One frame of the book build: the open spread, an optional leaf in
/// mid-turn, and how full the book is.
@immutable
class BookPose {
  const BookPose({
    required this.left,
    required this.right,
    this.caption,
    this.turn,
    this.leafFront = const [],
    this.fill = 0,
  });

  /// The left page's single slot and the right page's two slots.
  final BookSlot left;
  final List<BookSlot> right;
  final String? caption;

  /// Leaf progress 0 → 1 (right page over to the left), or null.
  final double? turn;

  /// What the turning leaf showed on the right before it lifted.
  final List<BookSlot> leafFront;

  /// Share of the book built (0–1): thickens the page stack on the left.
  final double fill;
}

/// BookAssembly (04): an open, cloth-bound book drawn at Figma size
/// (318×218 board) and scaled down to fit.
class BookAssembly extends StatelessWidget {
  const BookAssembly({super.key, required this.pose});

  final BookPose pose;

  static const _pagesOffset = AppBook.pagesOffset;
  static const _height =
      AppBook.groundShadowTop + AppBook.groundShadowHeight + AppBook.corner;

  @override
  Widget build(BuildContext context) {
    const page = AppBook.pageSize;
    final leftEdges = 2 + (pose.fill * 4).round();
    final rightEdges = math.max(2, 9 - (pose.fill * 6).round());
    return ExcludeSemantics(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: AppBook.boardSize.width,
          height: _height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: AppBook.groundShadowLeft,
                top: AppBook.groundShadowTop,
                width: AppBook.groundShadow.width,
                height: AppBook.groundShadow.height,
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(
                    sigmaX: AppBook.groundBlurSigma,
                    sigmaY: AppBook.groundBlurSigma,
                  ),
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppBook.groundTint,
                      borderRadius: BorderRadius.all(
                        Radius.circular(AppBook.groundRadius),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fromRect(
                rect: Offset.zero & AppBook.boardSize,
                child: const _Board(),
              ),
              for (var i = leftEdges; i > 0; i--) _edge(_pagesOffset.dx, i, -1),
              for (var i = rightEdges; i > 0; i--)
                _edge(_pagesOffset.dx + page.width, i, 1),
              Positioned(
                left: _pagesOffset.dx,
                top: _pagesOffset.dy,
                child: BookPage(
                  side: BookSide.left,
                  slots: [pose.left],
                  caption: pose.caption,
                ),
              ),
              Positioned(
                left: _pagesOffset.dx + page.width,
                top: _pagesOffset.dy,
                child: BookPage(side: BookSide.right, slots: pose.right),
              ),
              Positioned(
                left: _pagesOffset.dx + page.width - AppBook.gutter / 2,
                top: _pagesOffset.dy,
                width: AppBook.gutter,
                height: page.height,
                child: const IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppBook.clear,
                          AppBook.spineShade,
                          AppBook.clear,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (pose.turn case final double t) ..._leaf(t),
            ],
          ),
        ),
      ),
    );
  }

  /// Page-edge layer [i] under a page; [dir] −1 fans left, 1 fans right.
  Widget _edge(double x, int i, int dir) {
    return Positioned(
      left: x + dir * AppBook.edgeStep.dx * i,
      top: _pagesOffset.dy + AppBook.edgeStep.dy * i,
      width: AppBook.pageSize.width,
      height: AppBook.pageSize.height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: i.isOdd ? AppBook.edgeLight : AppBook.edgeDark,
          borderRadius: const BorderRadius.all(
            Radius.circular(AppBook.pageRadius),
          ),
          boxShadow: i == 1 ? null : AppBook.edgeShadow,
        ),
      ),
    );
  }

  /// The turning leaf: front face (right page) while t < 0.5, back face
  /// (a fresh left page) after; shading peaks mid-turn, and the leaf casts
  /// a shadow onto the page it uncovers.
  List<Widget> _leaf(double t) {
    const page = AppBook.pageSize;
    final front = t < 0.5;
    final lift = math.sin(math.pi * t);
    final angle = front ? -math.pi * t : math.pi * (1 - t);
    final face = front
        ? BookPage(side: BookSide.right, slots: pose.leafFront)
        : const BookPage(side: BookSide.left, slots: [emptySlot]);
    return [
      // Cast shadow on the right page, strongest near the spine.
      Positioned(
        left: _pagesOffset.dx + page.width,
        top: _pagesOffset.dy,
        width:
            page.width * (front ? math.cos(math.pi * t) : 0.0) +
            page.width * 0.7 * lift,
        height: page.height,
        child: IgnorePointer(
          child: Opacity(
            opacity: AppBook.castOpacity * lift,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppBook.castShade, AppBook.castShadeClear],
                ),
              ),
            ),
          ),
        ),
      ),
      Positioned(
        left: _pagesOffset.dx + (front ? page.width : 0),
        top: _pagesOffset.dy,
        child: Transform(
          alignment: front ? Alignment.centerLeft : Alignment.centerRight,
          transform: Matrix4.identity()
            ..setEntry(3, 2, AppBook.perspective)
            ..rotateY(angle),
          child: Stack(
            children: [
              face,
              Positioned.fill(
                child: Opacity(
                  opacity: AppBook.leafShadeOpacity * lift,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppBook.leafShadeStrong,
                          AppBook.leafShadeSoft,
                          AppBook.leafShadeMid,
                        ],
                        stops: [0, 0.6, 1],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Opacity(
                  opacity: lift,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppBook.clear, AppBook.sheen, AppBook.clear],
                        stops: [0.3, 0.55, 0.8],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ];
  }
}

class _Board extends StatelessWidget {
  const _Board();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        color: AppBook.board,
        borderRadius: BorderRadius.all(Radius.circular(AppBook.boardRadius)),
        boxShadow: AppBook.boardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.all(Radius.circular(AppBook.boardRadius)),
        child: Opacity(
          opacity: AppBook.textureOpacity,
          child: Image(
            image: AssetImage(AppTextures.bookCloth),
            repeat: ImageRepeat.repeat,
          ),
        ),
      ),
    );
  }
}
