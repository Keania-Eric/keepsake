import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_system.dart';
import '../../../core/utils/photo_image.dart';
import '../../../core/widgets/app_pressable.dart';
import '../../../data/models/photo.dart';

/// One square in the picker grid. [order] is the 1-based selection number
/// shown in the blue badge, or null when not picked.
class PickerTile extends StatelessWidget {
  const PickerTile({
    super.key,
    required this.photo,
    required this.index,
    required this.order,
    required this.onTap,
  });

  final Photo photo;

  /// Position in the library, for the accessibility label.
  final int index;
  final int? order;

  /// Null when the limit is reached and this photo isn't picked.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final picked = order != null;
    return AppPressable(
      onTap: onTap,
      selected: picked,
      semanticLabel: picked
          ? 'Photo ${index + 1}, selected $order'
          : 'Photo ${index + 1}',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final px =
              (constraints.maxWidth * MediaQuery.devicePixelRatioOf(context))
                  .round();
          return Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(
                color: AppSystem.tileLoading,
                child: Image(
                  image: photoImage(photo.asset, width: px),
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
              Positioned(
                right: AppSystem.badgeInset,
                bottom: AppSystem.badgeInset,
                child: _Badge(order: order),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Blue numbered badge; pops in with a spring when the photo is picked.
class _Badge extends StatefulWidget {
  const _Badge({required this.order});

  final int? order;

  @override
  State<_Badge> createState() => _BadgeState();
}

class _BadgeState extends State<_Badge> with SingleTickerProviderStateMixin {
  late final _pop = AnimationController(
    vsync: this,
    duration: AppMotion.badgePop,
    value: 1,
  );
  late final _scale = Tween(
    begin: AppMotion.badgePopFrom,
    end: 1.0,
  ).animate(CurvedAnimation(parent: _pop, curve: AppMotion.badgePopCurve));

  @override
  void didUpdateWidget(_Badge old) {
    super.didUpdateWidget(old);
    // Only a fresh pick pops; scrolling a picked tile into view does not.
    if (old.order == null && widget.order != null) _pop.forward(from: 0);
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final badge = SizedBox.square(
      dimension: AppSystem.badgeSize,
      child: DecoratedBox(
        // Figma: 1 pt white ring drawn inside the 22 pt circle.
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: order == null ? AppSystem.badgeEmpty : AppSystem.blue,
          border: Border.all(color: AppSystem.badgeRing),
        ),
        child: order == null
            ? null
            : Center(
                child: Text(
                  '$order',
                  maxLines: 1,
                  textScaler: TextScaler.noScaling,
                  style: AppSystem.badge,
                ),
              ),
      ),
    );
    return ExcludeSemantics(
      child: order == null
          ? badge
          : ScaleTransition(scale: _scale, child: badge),
    );
  }
}
