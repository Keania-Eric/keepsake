import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/tour/app_tour_dialog.dart';

/// A tour card over a dark dim (no blur): 02a · Quick tour prompt and
/// T4 · That's the tour. Backdrop fades in 180 ms; the card rises 12 pt
/// over 220 ms, and plays backwards before either action runs.
class TourModal extends StatefulWidget {
  const TourModal({
    super.key,
    required this.title,
    required this.body,
    required this.primaryLabel,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.onSecondary,
  });

  /// 02a · Quick tour?
  const TourModal.prompt({
    super.key,
    required VoidCallback onShowMeAround,
    required VoidCallback onNoThanks,
  }) : title = 'Quick tour?',
       body =
           'We’ll walk you through a demo book made with sample photos, '
           'from picking to delivery. Nothing is ordered or saved.',
       primaryLabel = 'Show me around',
       onPrimary = onShowMeAround,
       secondaryLabel = 'No thanks',
       onSecondary = onNoThanks;

  /// T4 · That's the tour.
  const TourModal.end({
    super.key,
    required VoidCallback onStartOwn,
    required VoidCallback onLookAround,
  }) : title = 'That’s the tour',
       body =
           'This was a demo book. Nothing was ordered, charged or added to '
           'your shelf.',
       primaryLabel = 'Start my own book',
       onPrimary = onStartOwn,
       secondaryLabel = 'Look around first',
       onSecondary = onLookAround;

  final String title;
  final String body;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String secondaryLabel;
  final VoidCallback onSecondary;

  @override
  State<TourModal> createState() => _TourModalState();
}

class _TourModalState extends State<TourModal>
    with SingleTickerProviderStateMixin {
  late final _in = AnimationController(
    vsync: this,
    duration: AppMotion.modalCard,
  )..forward();

  late final _dim = CurvedAnimation(
    parent: _in,
    curve: Interval(
      0,
      AppMotion.modalBackdrop.inMicroseconds /
          AppMotion.modalCard.inMicroseconds,
    ),
  );
  late final _card = CurvedAnimation(parent: _in, curve: AppMotion.modalCurve);

  @override
  void dispose() {
    _dim.dispose();
    _card.dispose();
    _in.dispose();
    super.dispose();
  }

  /// Plays the entrance backwards, then hands over.
  Future<void> _close(VoidCallback then) async {
    await _in.reverse();
    if (mounted) then();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: _dim,
          child: ModalBarrier(color: context.colors.dim, dismissible: false),
        ),
        // Centred on the whole screen as in Figma; equal top and bottom
        // padding keeps it clear of the notch without shifting it.
        Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.screenMargin,
              vertical: _safeVertical(context),
            ),
            child: AnimatedBuilder(
              animation: _card,
              builder: (context, child) => Opacity(
                opacity: _card.value.clamp(0, 1),
                child: Transform.translate(
                  offset: Offset(
                    0,
                    AppMotion.modalCardRise * (1 - _card.value),
                  ),
                  child: child,
                ),
              ),
              child: Semantics(
                scopesRoute: true,
                namesRoute: true,
                explicitChildNodes: true,
                label: widget.title,
                child: AppTourDialog(
                  title: widget.title,
                  body: widget.body,
                  primaryLabel: widget.primaryLabel,
                  onPrimary: () => _close(widget.onPrimary),
                  secondaryLabel: widget.secondaryLabel,
                  onSecondary: () => _close(widget.onSecondary),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  static double _safeVertical(BuildContext context) {
    final insets = MediaQuery.viewPaddingOf(context);
    return math.max(insets.top, insets.bottom) + AppSpacing.s8;
  }
}
