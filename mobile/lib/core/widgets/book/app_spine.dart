import 'package:material_ui/material_ui.dart';

import '../../theme/app_shadows.dart';
import '../../utils/context_ext.dart';
import 'book_light.dart';

enum AppSpineSize {
  /// Home shelf (02): 15 pt title, 22 pt above the foot.
  shelf(titleInset: 22),

  /// Small spines (01 Welcome): 12.5 pt title, 20 pt above the foot.
  small(titleInset: 20);

  const AppSpineSize({required this.titleInset});
  final double titleInset;
}

/// A book spine (Figma: `Spine · <book>`). Board in the cover shade, two
/// cream rules, the "K" mark, a rotated serif title and the book light.
class AppSpine extends StatelessWidget {
  const AppSpine({
    super.key,
    required this.title,
    required this.color,
    required this.inkColor,
    required this.width,
    required this.height,
    this.size = AppSpineSize.shelf,
    this.pattern,
  });

  final String title;
  final Color color;

  /// Title, mark and rule colour (cream on dark boards, dark on light ones).
  final Color inkColor;
  final double width;
  final double height;
  final AppSpineSize size;

  /// Printed pattern for patterned covers (Abuja Roadtrip petals).
  final ImageProvider? pattern;

  static const _ruleInset = 8.0;
  static const _markTop = 11.0;
  static const _ruleOpacity = 0.25;
  static const _markOpacity = 0.8;
  static const _radius = BorderRadius.only(
    topLeft: Radius.circular(2),
    topRight: Radius.circular(2),
    bottomLeft: Radius.circular(1),
    bottomRight: Radius.circular(1),
  );

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final titleStyle =
        (size == AppSpineSize.shelf ? text.bookSpine : text.bookSpineSmall)
            .copyWith(color: inkColor);
    final rule = ColoredBox(
      color: inkColor.withValues(alpha: _ruleOpacity),
      child: const SizedBox(height: 1, width: double.infinity),
    );
    return Semantics(
      label: 'Book: $title',
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: _radius,
          boxShadow: AppShadows.spine,
          image: pattern == null
              ? null
              : DecorationImage(image: pattern!, fit: BoxFit.cover),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned(left: 0, right: 0, top: _ruleInset, child: rule),
            Positioned(left: 0, right: 0, bottom: _ruleInset, child: rule),
            Positioned(
              left: 0,
              right: 0,
              top: _markTop,
              child: Opacity(
                opacity: _markOpacity,
                child: Text(
                  'K',
                  textAlign: TextAlign.center,
                  style: text.bookMark.copyWith(color: inkColor),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: size.titleInset,
              top: _markTop * 3,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: RotatedBox(
                  quarterTurns: 3,
                  child: Text(
                    title,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.fade,
                    style: titleStyle,
                  ),
                ),
              ),
            ),
            const Positioned.fill(child: BookLight()),
          ],
        ),
      ),
    );
  }
}
