import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../utils/assets.dart';
import '../utils/context_ext.dart';
import 'app_pressable.dart';

enum AppNavLeading { none, back, close }

/// Top nav bar (Figma: Nav bar · back + title + more / close / back).
/// 44 high, leading icon in a 48 pt hit area at x 8, centred title,
/// trailing action inset 16. Sits below the status bar (use inside SafeArea).
class AppNavBar extends StatelessWidget {
  const AppNavBar({
    super.key,
    this.title,
    this.leading = AppNavLeading.back,
    this.onLeading,
    this.trailing,
  });

  final String? title;
  final AppNavLeading leading;
  final VoidCallback? onLeading;
  final Widget? trailing;

  static const _hitWidth = 48.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final leadingIcon = switch (leading) {
      AppNavLeading.none => null,
      AppNavLeading.back => AppIcons.backChevron,
      AppNavLeading.close => AppIcons.close,
    };
    return SizedBox(
      height: AppSpacing.navBarHeight,
      child: NavigationToolbar(
        leading: leadingIcon == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(left: AppSpacing.s8),
                child: AppPressable(
                  key: const Key('navBar.leading'),
                  onTap: onLeading,
                  semanticLabel: leading == AppNavLeading.back
                      ? 'Back'
                      : 'Close',
                  child: SizedBox(
                    width: _hitWidth,
                    height: AppSpacing.navBarHeight,
                    // Figma: the close icon is centred in the hit area; the
                    // back chevron sits 14 pt from its left edge.
                    child: Align(
                      alignment: leading == AppNavLeading.back
                          ? AlignmentDirectional.centerStart
                          : Alignment.center,
                      child: Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: leading == AppNavLeading.back
                              ? AppSpacing.s14
                              : 0,
                        ),
                        child: SvgPicture.asset(
                          leadingIcon,
                          colorFilter: ColorFilter.mode(
                            colors.ink,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
        middle: title == null
            ? null
            : Text(
                title!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySMedium,
              ),
        trailing: trailing == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(right: AppSpacing.s16),
                child: trailing,
              ),
        middleSpacing: AppSpacing.s8,
      ),
    );
  }
}

/// Text action for the nav bar's trailing slot (15 "Help", 09 "Done").
class AppNavAction extends StatelessWidget {
  const AppNavAction({
    super.key,
    required this.label,
    required this.onTap,
    this.emphasized = false,
  });

  final String label;
  final VoidCallback? onTap;

  /// Ink + medium (09 "Done") instead of tertiary (15 "Help").
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final style = emphasized
        ? context.text.navTitle
        : context.text.bodyS.copyWith(color: context.colors.textTertiary);
    return AppPressable(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.minTouch),
        child: Center(widthFactor: 1, child: Text(label, style: style)),
      ),
    );
  }
}

/// Icon action for the nav bar's trailing slot (06 "⋯" more menu).
class AppNavIconAction extends StatelessWidget {
  const AppNavIconAction({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
  });

  final String icon;
  final String semanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      // 10 pt side padding puts the icon's right edge at Figma's x 364.
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s10),
        child: SizedBox(
          height: AppSpacing.minTouch,
          child: Center(
            widthFactor: 1,
            child: SvgPicture.asset(
              icon,
              colorFilter: ColorFilter.mode(
                context.colors.ink,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
