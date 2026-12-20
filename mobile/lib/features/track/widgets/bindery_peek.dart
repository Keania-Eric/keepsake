import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/assets.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/app_pressable.dart';
import '../../../data/repositories/mock_data.dart';

/// Bindery peek card (15): the latest photo from the press, 90 pt tall,
/// caption over a dark fade. Tap → 15c.
class BinderyPeekCard extends StatelessWidget {
  const BinderyPeekCard({super.key, required this.onOpen});

  final VoidCallback onOpen;

  static const _height = 90.0;
  static const _fade = 50.0;
  static const _decode = 966;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppPressable(
      key: const Key('track.peek'),
      onTap: onOpen,
      semanticLabel: 'Open the photo from the bindery',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: SizedBox(
          height: _height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const Image(
                image: ResizeImage(
                  AssetImage(AppImages.binderyPeek),
                  width: _decode,
                ),
                fit: BoxFit.cover,
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: _fade,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        colors.photoScrim.withValues(alpha: 0),
                        colors.photoScrim,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: AppSpacing.s12,
                bottom: AppSpacing.s6 + 1,
                child: Text(
                  'A peek from the bindery · ${MockData.binderyPeekTime}',
                  style: context.text.caption.copyWith(
                    color: colors.surfaceCard,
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

/// 15c · Bindery peek: the photo full-screen on a dark backdrop with its
/// caption. Tap anywhere to close.
Future<void> showBinderyPeek(BuildContext context) => showGeneralDialog<void>(
  context: context,
  barrierDismissible: true,
  barrierLabel: 'Close photo',
  barrierColor: context.colors.peekBackdrop,
  transitionDuration: MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : AppMotion.control,
  pageBuilder: (context, _, _) =>
      const Material(type: MaterialType.transparency, child: BinderyPeekView()),
);

class BinderyPeekView extends StatelessWidget {
  const BinderyPeekView({super.key});

  static const _photoRatio = 360 / 270;
  static const _inset = 15.0;
  static const _closeBottom = AppSpacing.s40 + 4;
  static const _captionAlpha = 0.7;
  static const _hintAlpha = 0.55;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final ink = colors.onDark;
    return GestureDetector(
      key: const Key('track.peekView'),
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).pop(),
      child: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: _inset),
              child: AspectRatio(
                aspectRatio: _photoRatio,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.md + 2),
                  child: const Image(
                    image: AssetImage(AppImages.binderyPeek),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            Text(
              'A peek from the bindery',
              style: text.peekTitle.copyWith(color: ink),
            ),
            const SizedBox(height: AppSpacing.s4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
              child: Text(
                'Today, ${MockData.binderyPeekTime} · your pages on the press '
                'in Lagos',
                textAlign: TextAlign.center,
                style: text.fieldLabel.copyWith(
                  color: ink.withValues(alpha: _captionAlpha),
                ),
              ),
            ),
            const Spacer(),
            Text(
              'Tap anywhere to close',
              style: text.bodyXs.copyWith(
                color: ink.withValues(alpha: _hintAlpha),
              ),
            ),
            const SizedBox(height: _closeBottom),
          ],
        ),
      ),
    );
  }
}
