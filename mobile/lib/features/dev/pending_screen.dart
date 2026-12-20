import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_ext.dart';
import '../../core/widgets/app_nav_bar.dart';
import '../../core/widgets/app_paper_background.dart';

/// Stand-in for flow screens not built yet, so navigation can be walked
/// end to end. Replaced screen by screen during Phase 4.
class PendingScreen extends StatelessWidget {
  const PendingScreen({super.key, required this.figmaName});

  final String figmaName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          child: Column(
            children: [
              AppNavBar(
                title: figmaName,
                onLeading: () => context.canPop() ? context.pop() : null,
              ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.screenMargin),
                    child: Text(
                      'Not built yet',
                      key: const Key('pending.label'),
                      style: context.text.body.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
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
