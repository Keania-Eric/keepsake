import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_motion.dart';
import '../../theme/app_spacing.dart';
import '../../utils/assets.dart';
import '../../utils/context_ext.dart';

enum AppChapterState { done, placing, queued }

/// One chapter found while building the book.
@immutable
class AppChapter {
  const AppChapter({
    required this.name,
    required this.detail,
    required this.state,
  });

  final String name;

  /// "8 photos"; replaced by "placing…" while placing.
  final String detail;
  final AppChapterState state;
}

/// Chapter rows (04 Building): "CHAPTERS WE FOUND", then serif chapter names
/// with done / placing / queued states and 1 pt dividers.
class AppChapterList extends StatelessWidget {
  const AppChapterList({
    super.key,
    required this.chapters,
    this.heading = 'Chapters we found',
    this.animate = false,
  });

  final List<AppChapter> chapters;
  final String heading;

  /// Spin the placing ring and pulse its label (04). Off for static use
  /// and when the system asks for reduced motion.
  final bool animate;

  static const _icon = 18.0;
  // 50 + 1 pt divider = the 51 pt row pitch in 04.
  static const _rowHeight = 50.0;
  static const _placingOpacity = 0.5;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final live = animate && !MediaQuery.disableAnimationsOf(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          heading.toUpperCase(),
          style: text.eyebrow.copyWith(color: colors.textTertiary),
        ),
        const SizedBox(height: AppSpacing.s6),
        for (final (i, c) in chapters.indexed) ...[
          if (i > 0)
            Divider(height: 1, thickness: 1, color: colors.lineDefault),
          MergeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _rowHeight),
              child: Row(
                spacing: AppSpacing.s12,
                children: [
                  _Live(
                    spin: live && c.state == AppChapterState.placing,
                    child: SvgPicture.asset(
                      switch (c.state) {
                        AppChapterState.done => AppIcons.checkFilled,
                        AppChapterState.placing => AppIcons.progressRing,
                        AppChapterState.queued => AppIcons.circleEmpty,
                      },
                      width: _icon,
                      height: _icon,
                      semanticsLabel: c.state.name,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      c.name,
                      style: text.titleXs.copyWith(
                        color: c.state == AppChapterState.queued
                            ? colors.textDisabled
                            : colors.ink,
                      ),
                    ),
                  ),
                  switch (c.state) {
                    AppChapterState.done || AppChapterState.queued => Text(
                      c.detail,
                      style: text.label.copyWith(color: colors.textSecondary),
                    ),
                    AppChapterState.placing => _Live(
                      pulseFrom: live ? _placingOpacity : null,
                      child: Opacity(
                        opacity: live ? 1 : _placingOpacity,
                        child: Text(
                          'placing…',
                          style: text.label.copyWith(color: colors.accent),
                        ),
                      ),
                    ),
                  },
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Spins its child (placing ring) or pulses its opacity between
/// [pulseFrom] and 1 (placing label). Plain child when neither is set.
class _Live extends StatefulWidget {
  const _Live({required this.child, this.spin = false, this.pulseFrom});

  final Widget child;
  final bool spin;
  final double? pulseFrom;

  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> with SingleTickerProviderStateMixin {
  AnimationController? _c;

  bool get _on => widget.spin || widget.pulseFrom != null;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(_Live old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (_on && _c == null) {
      _c = AnimationController(
        vsync: this,
        duration: widget.spin ? AppMotion.chapterSpin : AppMotion.placingPulse,
      );
      if (widget.spin) {
        _c!.repeat();
      } else {
        _c!.repeat(reverse: true);
      }
    } else if (!_on && _c != null) {
      _c!.dispose();
      _c = null;
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    if (c == null) return widget.child;
    if (widget.spin) return RotationTransition(turns: c, child: widget.child);
    final from = widget.pulseFrom ?? 1;
    return FadeTransition(
      opacity: Tween(begin: from, end: 1.0).animate(c),
      child: widget.child,
    );
  }
}
