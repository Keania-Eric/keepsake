import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/photo_image.dart';
import '../../../core/widgets/app_pressable.dart';
import '../../../core/widgets/app_sheet.dart';

/// 09e · Add a photo: the picked photos, unused first; tap one to fill the
/// slot. Returns the chosen asset, or null on Cancel.
Future<String?> showAddPhotoSheet(
  BuildContext context, {
  required List<String> photos,
  required bool Function(String asset) onPage,
}) => showAppSheet<String>(
  context: context,
  padding: const EdgeInsets.fromLTRB(
    AppSpacing.screenMargin,
    AppSpacing.s14,
    AppSpacing.screenMargin,
    0,
  ),
  // From the window: screens and the sheet's SafeArea consume it.
  builder: (_) => AddPhotoSheet(
    photos: photos,
    onPage: onPage,
    bottomInset: MediaQueryData.fromView(View.of(context)).viewPadding.bottom,
  ),
);

class AddPhotoSheet extends StatelessWidget {
  const AddPhotoSheet({
    super.key,
    required this.photos,
    required this.onPage,
    this.bottomInset = 0,
  });

  final List<String> photos;
  final bool Function(String asset) onPage;

  /// Home-indicator inset the sheet pads below this content.
  final double bottomInset;

  static const _columns = 4;
  static const _gap = AppSpacing.s6;

  /// Figma 09e: a fixed 470 pt sheet; the grid scrolls inside it.
  static const height = 470.0;
  static const _maxShare = 0.8;
  static const _titleRow = 36.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final screen = MediaQuery.sizeOf(context).height;
    // The sheet adds the grabber (28 pt) and the home-indicator inset.
    final chrome = AppSpacing.s14 * 2 + bottomInset;
    return SizedBox(
      height: (height - chrome).clamp(0, screen * _maxShare),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cancel keeps a 44 pt target without making the row taller.
          SizedBox(
            height: _titleRow,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Text('Add a photo', style: text.displayXs),
                ),
                Positioned(
                  right: 0,
                  top: (_titleRow - AppSpacing.minTouch) / 2,
                  child: AppPressable(
                    key: const Key('edit.add.cancel'),
                    onTap: () => Navigator.of(context).pop(),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSpacing.minTouch,
                      ),
                      child: Center(
                        widthFactor: 1,
                        child: Text(
                          'Cancel',
                          style: text.bodyM.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            'From the photos you picked · unused first',
            style: text.label.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.s10),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: _columns,
                mainAxisSpacing: _gap,
                crossAxisSpacing: _gap,
              ),
              itemCount: photos.length,
              itemBuilder: (context, i) => _Tile(
                key: Key('edit.add.$i'),
                asset: photos[i],
                onPage: onPage(photos[i]),
                onTap: () => Navigator.of(context).pop(photos[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    super.key,
    required this.asset,
    required this.onPage,
    required this.onTap,
  });

  final String asset;
  final bool onPage;
  final VoidCallback onTap;

  static const _decode = 243;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppPressable(
      onTap: onTap,
      semanticLabel: onPage ? 'Photo, already on a page' : 'Photo',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.thumb),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image(
              image: photoImage(asset, width: _decode),
              fit: BoxFit.cover,
            ),
            if (onPage)
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s4),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.photoScrim,
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s4 + 1,
                        vertical: AppSpacing.s2 / 2,
                      ),
                      child: Text(
                        'On page',
                        style: context.text.micro.copyWith(
                          color: colors.surfaceCard,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
