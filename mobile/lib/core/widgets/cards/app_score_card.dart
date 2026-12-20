import 'package:material_ui/material_ui.dart';

import '../../theme/app_radii.dart';
import '../../theme/app_spacing.dart';
import '../../utils/context_ext.dart';
import 'app_card_surface.dart';
import 'app_score_ring.dart';

/// Score card (06 Your book): ring, headline and a one-line nudge.
class AppScoreCard extends StatelessWidget {
  const AppScoreCard({
    super.key,
    required this.score,
    required this.title,
    required this.body,
  });

  final int score;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return AppCardSurface(
      radius: AppRadii.cardLarge,
      padding: const EdgeInsets.all(AppSpacing.s18),
      child: Row(
        spacing: AppSpacing.s16,
        children: [
          AppScoreRing(score: score),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s4,
              children: [
                Text(title, style: text.navTitle),
                Text(
                  body,
                  style: text.label.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
