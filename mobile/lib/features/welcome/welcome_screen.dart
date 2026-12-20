import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/assets.dart';
import '../../core/utils/context_ext.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_paper_background.dart';
import 'widgets/welcome_shelf.dart';

/// 01 · Welcome: first run. On short screens the shelf scales down first;
/// only below its floor does the page scroll.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  /// Puts the plank at y412 on the 844 pt frame, as in Figma.
  static const _shelfBias = 0.53;

  /// Below this the shelf stops shrinking and the page scrolls instead.
  static const _shelfFloor = 140.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return Scaffold(
      body: AppPaperBackground(
        texture: AppTextures.welcomeLinen,
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenMargin,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppSpacing.s24),
                      Semantics(
                        header: true,
                        label: 'Keepsake',
                        child: ExcludeSemantics(
                          child: Text(
                            'KEEPSAKE',
                            textAlign: TextAlign.center,
                            style: text.wordmark,
                          ),
                        ),
                      ),
                      const Expanded(
                        child: ShelfHeightFloor(
                          floor: _shelfFloor,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: AppSpacing.s16,
                            ),
                            child: Align(
                              alignment: Alignment(0, _shelfBias),
                              child: WelcomeShelf(),
                            ),
                          ),
                        ),
                      ),
                      Text(
                        'Your camera roll,\nbound in linen.',
                        style: text.displayXl,
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      Text(
                        'Pick 20 to 60 photos. We lay them out into a coffee-table '
                        'book in about five minutes, then print and deliver it to '
                        'your door.',
                        style: text.body.copyWith(color: colors.textSecondary),
                      ),
                      const SizedBox(height: AppSpacing.s24 + AppSpacing.s4),
                      AppButton(
                        key: const Key('welcome.start'),
                        label: 'Make your first book',
                        onPressed: () => context.pushNamed(Routes.pick),
                      ),
                      const SizedBox(height: AppSpacing.s14),
                      Text(
                        'No sign-up needed until checkout',
                        textAlign: TextAlign.center,
                        style: text.caption.copyWith(color: colors.textFaint),
                      ),
                      const SizedBox(height: AppSpacing.s24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
