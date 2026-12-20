import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_cover.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/book/app_cover_book.dart';
import '../../../data/models/book.dart';
import '../../../data/models/cover_design.dart';

/// 07's CoverCarousel: one book per template, neighbours peeking at 70%
/// size. Fills its height; the book sits on the bottom edge.
class CoverCarousel extends StatefulWidget {
  const CoverCarousel({
    super.key,
    required this.book,
    required this.design,
    required this.photo,
    required this.onChanged,
  });

  final Book book;
  final CoverDesign design;
  final ImageProvider? photo;
  final ValueChanged<int> onChanged;

  /// Figma: centre-to-centre 223 pt on a 390 pt screen.
  static const viewportFraction = 0.572;

  @override
  State<CoverCarousel> createState() => _CoverCarouselState();
}

class _CoverCarouselState extends State<CoverCarousel> {
  late final _controller = PageController(
    viewportFraction: CoverCarousel.viewportFraction,
    initialPage: CoverTemplate.values.indexOf(widget.design.template),
  );

  @override
  void didUpdateWidget(CoverCarousel old) {
    super.didUpdateWidget(old);
    final i = CoverTemplate.values.indexOf(widget.design.template);
    if (_controller.hasClients && _controller.page?.round() != i) {
      final reduce = MediaQuery.disableAnimationsOf(context);
      if (reduce) {
        _controller.jumpToPage(i);
      } else {
        _controller.animateToPage(
          i,
          duration: AppMotion.screenPush,
          curve: AppMotion.screenPushCurve,
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        const face = AppCover.faceSize;
        final byHeight =
            (c.maxHeight - AppCover.backOffset) * face.width / face.height;
        final width = math.max(0.0, math.min(face.width, byHeight));
        return PageView.builder(
          key: const Key('cover.carousel'),
          controller: _controller,
          itemCount: CoverTemplate.values.length,
          onPageChanged: widget.onChanged,
          itemBuilder: (context, i) {
            final template = CoverTemplate.values[i];
            final design = widget.design.copyWith(template: template);
            return AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final page =
                    _controller.hasClients &&
                        _controller.position.haveDimensions
                    ? _controller.page ?? i.toDouble()
                    : CoverTemplate.values
                          .indexOf(widget.design.template)
                          .toDouble();
                final t = (page - i).abs().clamp(0.0, 1.0);
                final scale = 1 - (1 - AppCover.neighbourScale) * t;
                final opacity = 1 - (1 - AppCover.neighbourOpacity) * t;
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: Opacity(
                    opacity: opacity,
                    child: Transform.scale(
                      scale: scale,
                      alignment: Alignment.bottomCenter,
                      child: child,
                    ),
                  ),
                );
              },
              child: Semantics(
                label: '${template.label} cover',
                child: OverflowBox(
                  maxWidth: double.infinity,
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.rule),
                    child: AppCoverBook(
                      design: design,
                      title: widget.book.title,
                      subtitle: widget.book.subtitle ?? '',
                      photo: widget.photo,
                      width: width,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// Position dots under the carousel: 5 pt dots, the current one an 18×4 bar.
class CoverDots extends StatelessWidget {
  const CoverDots({super.key, required this.count, required this.index});

  final int count;
  final int index;

  static const _dot = 5.0;
  static const _bar = Size(18, 4);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.s4),
          AnimatedContainer(
            duration: AppMotion.control,
            width: i == index ? _bar.width : _dot,
            height: i == index ? _bar.height : _dot,
            decoration: BoxDecoration(
              color: i == index ? colors.ink : colors.tilePlaceholder,
              borderRadius: BorderRadius.circular(_dot),
            ),
          ),
        ],
      ],
    );
  }
}
