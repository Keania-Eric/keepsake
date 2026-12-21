import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';
import '../theme/app_radii.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/context_ext.dart';
import 'app_pressable.dart';

/// Ink toast with an Undo action (Figma: Toast / Undo, Undo bar=Page/Spread).
/// Without [onUndo] it is a plain notice (06a "Link copied").
/// 48 high, 14 pt radius. When [visible] turns true it rises 8 pt in 180 ms;
/// the caller hides it after [AppMotion.toastVisible].
class AppUndoToast extends StatelessWidget {
  const AppUndoToast({
    super.key,
    required this.message,
    this.onUndo,
    this.actionLabel = 'Undo',
    this.visible = true,
  });

  static const minHeight = 48.0;

  final String message;
  final String actionLabel;
  final VoidCallback? onUndo;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: AppMotion.toastIn,
        child: AnimatedSlide(
          offset: visible
              ? Offset.zero
              : const Offset(0, AppMotion.toastRise / minHeight),
          duration: AppMotion.toastIn,
          curve: AppMotion.standardCurve,
          child: Semantics(
            liveRegion: true,
            child: Container(
              constraints: const BoxConstraints(minHeight: minHeight),
              padding: EdgeInsets.only(
                left: AppSpacing.s16,
                right: onUndo == null ? AppSpacing.s16 : 0,
              ),
              decoration: BoxDecoration(
                color: colors.ink,
                borderRadius: AppRadii.toast,
                boxShadow: AppShadows.toast,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      message,
                      style: text.bodyM.copyWith(color: colors.surfaceCard),
                    ),
                  ),
                  if (onUndo != null)
                    AppPressable(
                      key: const Key('toast.undo'),
                      onTap: onUndo,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: minHeight,
                          minWidth: AppSpacing.minTouch,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s12,
                          ),
                          child: Center(
                            widthFactor: 1,
                            child: Text(
                              actionLabel,
                              style: AppTypography.weight(
                                text.bodyM,
                                600,
                              ).copyWith(color: colors.accentOnInk),
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    // Keeps the row 48 high without the action.
                    const SizedBox(height: minHeight),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows [message] as a plain notice toast over the current screen for
/// [AppMotion.toastVisible], for screens without a toast of their own.
void showAppNotice(BuildContext context, String message) {
  final overlay = Overlay.of(context);
  final entry = OverlayEntry(
    builder: (context) => Positioned(
      left: AppSpacing.s16,
      right: AppSpacing.s16,
      bottom: MediaQuery.paddingOf(context).bottom + AppSpacing.s8,
      child: AppUndoToast(key: const Key('app.notice'), message: message),
    ),
  );
  overlay.insert(entry);
  Future<void>.delayed(AppMotion.toastVisible, () {
    if (entry.mounted) entry.remove();
  });
}
