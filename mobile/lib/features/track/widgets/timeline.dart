import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/assets.dart';
import '../../../core/utils/context_ext.dart';
import '../track_view_model.dart';
import 'track_ride.dart';

/// The tracker's four steps on a vertical line (15). Done steps get a
/// filled check and an ink line, the current one a terracotta ring, future
/// ones a hollow dot and faded text.
class Timeline extends StatelessWidget {
  const Timeline({super.key, required this.steps, required this.peek});

  final List<TrackStep> steps;

  /// The bindery photo card, shown under the step that asks for it.
  final Widget peek;

  static const rail = 36.0;
  static const _textInset = 16.0;
  static const _stepGap = AppSpacing.s24 + 4;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, s) in steps.indexed)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: rail,
                  child: _Rail(
                    state: s.state,
                    last: i == steps.length - 1,
                    // The ride runs on the line leading into the current step.
                    ride:
                        i + 1 < steps.length &&
                        steps[i + 1].state == TrackStatus.current,
                  ),
                ),
                const SizedBox(width: _textInset),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i == steps.length - 1 ? 0 : _stepGap,
                    ),
                    child: _StepText(step: s, peek: s.peek ? peek : null),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({required this.state, required this.last, required this.ride});

  final TrackStatus state;
  final bool last;
  final bool ride;

  static const _line = 2.0;
  static const _markerTop = 1.0;
  static const _haloTop = -6.0;
  static const _done = 20.0;
  static const _halo = 33.0;
  static const _future = 18.0;
  static const _check = Size(9, 6);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final Widget marker = switch (state) {
      TrackStatus.done => Container(
        width: _done,
        height: _done,
        decoration: BoxDecoration(color: colors.ink, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: SvgPicture.asset(
          AppIcons.checkSmall,
          width: _check.width,
          height: _check.height,
        ),
      ),
      TrackStatus.current => const _CurrentDot(),
      TrackStatus.future => Container(
        width: _future,
        height: _future,
        decoration: BoxDecoration(
          color: colors.surfaceSheet,
          shape: BoxShape.circle,
          border: Border.all(color: colors.lineSubtle),
        ),
      ),
    };
    final lineColor = state == TrackStatus.done
        ? colors.ink
        : colors.lineSubtle;
    // (top, size): markers sit on the title; the halo spills above it.
    final (top, size) = switch (state) {
      TrackStatus.done => (_markerTop, _done),
      TrackStatus.current => (_haloTop, _halo),
      TrackStatus.future => (_markerTop * 2, _future),
    };
    return Column(
      children: [
        SizedBox(
          height: top + size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: top,
                left: (Timeline.rail - size) / 2,
                width: size,
                height: size,
                child: marker,
              ),
            ],
          ),
        ),
        if (!last)
          Expanded(
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Container(width: _line, color: lineColor),
                if (ride) const Positioned.fill(child: TrackRide()),
              ],
            ),
          ),
      ],
    );
  }
}

/// Terracotta dot in a blush ring inside an 18% halo.
class _CurrentDot extends StatelessWidget {
  const _CurrentDot();

  static const _halo = 33.0;
  static const _ring = 14.0;
  static const _dot = 10.0;
  static const _haloAlpha = 0.18;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget disc(double d, Color c) => Container(
      width: d,
      height: d,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
    );
    return Stack(
      alignment: Alignment.center,
      children: [
        disc(_halo, colors.accent.withValues(alpha: _haloAlpha)),
        disc(_ring, colors.accentTint),
        disc(_dot, colors.accent),
      ],
    );
  }
}

class _StepText extends StatelessWidget {
  const _StepText({required this.step, required this.peek});

  final TrackStep step;
  final Widget? peek;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final future = step.state == TrackStatus.future;
    final current = step.state == TrackStatus.current;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          step.title,
          style: text.titleS.copyWith(
            color: future ? colors.textDisabled : colors.ink,
          ),
        ),
        const SizedBox(height: AppSpacing.s6 + 1),
        Text(
          step.meta,
          style: text.caption.copyWith(
            color: current ? colors.accent : colors.textMuted,
          ),
        ),
        const SizedBox(height: AppSpacing.s2),
        Text(
          step.body,
          style: text.timelineBody.copyWith(
            color: future ? colors.textDisabled : colors.textMuted,
          ),
        ),
        if (peek case final Widget p) ...[
          const SizedBox(height: AppSpacing.s6),
          p,
        ],
      ],
    );
  }
}
