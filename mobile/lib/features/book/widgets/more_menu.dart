import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/assets.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_sheet_option.dart';

enum MoreAction { rename, preview, duplicate, share, delete }

/// Opens 06a and resolves to the row tapped, or null if dismissed.
Future<MoreAction?> showMoreMenu(BuildContext context) =>
    showAppSheet<MoreAction>(
      context: context,
      // Figma 06a: the last row sits right on the home-indicator inset.
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenMargin,
        AppSpacing.s16,
        AppSpacing.screenMargin,
        0,
      ),
      builder: (_) => const MoreMenu(),
    );

/// 06a · More menu (content of an [AppSheet]): rows 56+ high with 36 pt round icon wells; the
/// destructive row is terracotta on a tinted well.
class MoreMenu extends StatelessWidget {
  const MoreMenu({super.key});

  static const _rows = [
    (MoreAction.rename, AppIcons.menuRename, 'Rename book', null),
    (
      MoreAction.preview,
      AppIcons.menuPreview,
      'Preview book',
      'Flip through it like the real thing',
    ),
    (
      MoreAction.duplicate,
      AppIcons.menuDuplicate,
      'Duplicate',
      'Start a new book from this one',
    ),
    (
      MoreAction.share,
      AppIcons.menuShare,
      'Share a sneak peek',
      'Send a link people can flip through',
    ),
    (MoreAction.delete, AppIcons.menuDelete, 'Delete draft', null),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (action, icon, title, subtitle) in _rows)
          AppSheetOption(
            key: Key('more.${action.name}'),
            title: title,
            subtitle: subtitle,
            strongTitle: false,
            destructive: action == MoreAction.delete,
            leading: _Well(
              icon: icon,
              destructive: action == MoreAction.delete,
            ),
            onTap: () => Navigator.of(context).pop(action),
          ),
      ],
    );
  }
}

/// 36 pt round well holding a menu glyph.
class _Well extends StatelessWidget {
  const _Well({required this.icon, required this.destructive});

  final String icon;
  final bool destructive;

  static const size = 36.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = destructive ? colors.accent : colors.ink;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: destructive ? colors.accentTint : colors.surfaceSunken,
        shape: BoxShape.circle,
      ),
      child: SvgPicture.asset(
        icon,
        colorFilter: ColorFilter.mode(ink, BlendMode.srcIn),
      ),
    );
  }
}
