import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/assets.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/photo_image.dart';
import '../../../core/widgets/app_pressable.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/book/app_cover_face.dart';
import '../../../data/models/book.dart';
import '../../../data/repositories/mock_data.dart';

/// 14a · Share a sneak peek. Returns true when "Open" was chosen.
Future<bool?> showShareSheet(BuildContext context, Book book) =>
    showAppSheet<bool>(
      context: context,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenMargin,
        AppSpacing.s14,
        AppSpacing.screenMargin,
        AppSpacing.s8,
      ),
      builder: (context) => ShareSheet(book: book),
    );

/// The link card with Copy, then WhatsApp, More, Instagram and Open.
/// Without a share or URL plugin, the first three copy the link too.
class ShareSheet extends StatefulWidget {
  const ShareSheet({super.key, required this.book});

  final Book book;

  @override
  State<ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<ShareSheet> {
  bool _copied = false;

  void _copy() {
    setState(() => _copied = true);
    Clipboard.setData(const ClipboardData(text: MockData.peekLink));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final b = widget.book;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Share a sneak peek', style: text.sheetTitle),
        const SizedBox(height: AppSpacing.s4),
        Text(
          'Anyone with the link can flip through ${b.title}. They can’t edit '
          'it or see what you paid.',
          style: text.bodyM.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s18),
        _LinkCard(book: b, copied: _copied, onCopy: _copy),
        const SizedBox(height: AppSpacing.s20 + 2),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _Target(
              label: 'WhatsApp',
              icon: AppIcons.shareWhatsapp,
              fill: colors.whatsapp,
              onTap: _copy,
            ),
            _Target(
              label: 'More',
              icon: AppIcons.shareMore,
              fill: colors.shareTarget,
              onTap: _copy,
            ),
            _Target(
              label: 'Instagram',
              icon: AppIcons.shareInstagram,
              fill: colors.shareTarget,
              onTap: _copy,
            ),
            _Target(
              label: 'Open',
              icon: AppIcons.shareOpen,
              fill: colors.shareTarget,
              onTap: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
        SizedBox(height: MediaQuery.paddingOf(context).bottom),
      ],
    );
  }
}

class _LinkCard extends StatelessWidget {
  const _LinkCard({
    required this.book,
    required this.copied,
    required this.onCopy,
  });

  final Book book;
  final bool copied;
  final VoidCallback onCopy;

  static const _cover = Size(44, 56);
  static const _pill = Size(62, 34);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final photo = book.cover.wrapPhoto ?? book.coverPhoto;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s10),
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.card),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        spacing: AppSpacing.s12,
        children: [
          SizedBox.fromSize(
            size: _cover,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.s2 + 1),
              child: AppCoverFace(
                design: book.cover,
                title: book.title,
                subtitle: book.subtitle ?? '',
                photo: photo == null ? null : photoImage(photo),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySMedium,
                ),
                Text(
                  MockData.peekLink,
                  key: const Key('placed.link'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.label.copyWith(color: colors.textSecondary),
                ),
              ],
            ),
          ),
          AppPressable(
            key: const Key('placed.copy'),
            onTap: onCopy,
            child: Container(
              constraints: BoxConstraints(
                minWidth: _pill.width,
                minHeight: _pill.height,
              ),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14),
              decoration: BoxDecoration(
                color: colors.ink,
                borderRadius: BorderRadius.circular(_pill.height / 2),
              ),
              child: Center(
                widthFactor: 1,
                child: Text(
                  copied ? 'Copied' : 'Copy',
                  style: text.bodySMedium.copyWith(color: colors.surfaceCard),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Target extends StatelessWidget {
  const _Target({
    required this.label,
    required this.icon,
    required this.fill,
    required this.onTap,
  });

  final String label;
  final String icon;
  final Color fill;
  final VoidCallback onTap;

  static const _size = 54.0;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      key: Key('placed.share.$label'),
      onTap: onTap,
      semanticLabel: label,
      child: Column(
        spacing: AppSpacing.s6 + 1,
        children: [
          Container(
            width: _size,
            height: _size,
            decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: SvgPicture.asset(icon),
          ),
          Text(label, style: context.text.label),
        ],
      ),
    );
  }
}
