import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/photo_image.dart';
import '../../core/utils/view_state.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_paper_background.dart';
import '../../core/widgets/app_state_message.dart';
import '../../core/widgets/app_undo_toast.dart';
import '../../core/widgets/book/app_cover_book.dart';
import '../../data/models/book.dart';
import '../../data/repositories/book_repository.dart';
import '../../data/repositories/order_repository.dart';
import 'placed_view_model.dart';
import 'widgets/edition_seal.dart';
import 'widgets/mini_shelf.dart';
import 'widgets/share_sheet.dart';

/// 14 · Order placed. Track my book → /track?from=order; share → 14a.
class PlacedScreen extends StatefulWidget {
  const PlacedScreen({super.key, this.paying, this.paid = false});

  /// An order to confirm first: back from Paystack's page (web).
  final String? paying;

  /// The payment went through just now.
  final bool paid;

  @override
  State<PlacedScreen> createState() => _PlacedScreenState();
}

class _PlacedScreenState extends State<PlacedScreen> {
  late final _vm = PlacedViewModel(
    books: context.read<BookRepository>(),
    orders: context.read<OrderRepository>(),
    paying: widget.paying,
    paid: widget.paid,
  );

  static const _bookWidth = 195.0;

  /// Seal centre from the book's top centre (Figma 284, 362).
  static const _sealOffset = Offset(89, 184);
  static const _stageHeight = 300.0;

  @override
  void initState() {
    super.initState();
    _vm.load();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  Future<void> _share() async {
    final b = _vm.book;
    if (b == null) return;
    final open = await showShareSheet(context, b);
    if (open == true && mounted) {
      await context.pushNamed(
        Routes.preview,
        queryParameters: const {'peek': '1'},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: _vm,
            builder: (context, _) => switch (_vm.state) {
              Loading() => const SizedBox.shrink(),
              Empty() || Failed() => switch (_vm.unpaid) {
                final unpaid? => AppStateMessage(
                  text: unpaid,
                  action: 'Back to payment',
                  actionKey: const Key('placed.payment'),
                  onAction: () => context.goNamed(Routes.payment),
                ),
                null => AppStateMessage(
                  text: 'We couldn’t find your order.',
                  action: 'Go home',
                  actionKey: const Key('placed.home'),
                  onAction: () => context.goNamed(Routes.home),
                ),
              },
              Ready(:final data) => Stack(
                children: [
                  Positioned.fill(child: _placed(context, data)),
                  Positioned(
                    left: AppSpacing.s16,
                    right: AppSpacing.s16,
                    bottom: AppSpacing.s8,
                    child: AppUndoToast(
                      key: const Key('placed.toast'),
                      visible: _vm.notice != null,
                      message: _vm.notice ?? '',
                    ),
                  ),
                ],
              ),
            },
          ),
        ),
      ),
    );
  }

  Widget _placed(BuildContext context, Book data) {
    final colors = context.colors;
    final text = context.text;
    return LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: c.maxHeight),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              AppSpacing.s36,
              AppSpacing.screenMargin,
              AppSpacing.s20,
            ),
            child: Column(
              children: [
                Text(
                  'ORDER CONFIRMED',
                  style: text.eyebrow.copyWith(color: colors.textTertiary),
                ),
                const SizedBox(height: AppSpacing.s20 + 3),
                SizedBox(
                  height: _stageHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      AppCoverBook(
                        design: data.cover,
                        title: data.title,
                        subtitle: data.subtitle ?? '',
                        width: _bookWidth,
                        photo: switch (data.cover.wrapPhoto ??
                            data.coverPhoto) {
                          final String p => photoImage(p),
                          null => null,
                        },
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: _sealOffset.dy,
                        child: Center(
                          child: Transform.translate(
                            offset: Offset(_sealOffset.dx, 0),
                            child: EditionSeal(edition: _vm.edition),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'Off to the bindery.',
                  textAlign: TextAlign.center,
                  style: text.displayPlaced,
                ),
                const SizedBox(height: AppSpacing.s20 - 1),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s6,
                  ),
                  child: Text(
                    _vm.message,
                    key: const Key('placed.message'),
                    textAlign: TextAlign.center,
                    style: text.bodyLoose.copyWith(color: colors.textSecondary),
                  ),
                ),
                const SizedBox(height: AppSpacing.s40 + 2),
                MiniShelf(newSpine: AppCoverBook.boardFor(data.cover)),
                const SizedBox(height: AppSpacing.s24 + 3),
                AppButton(
                  key: const Key('placed.track'),
                  label: 'Track my book',
                  onPressed: () => context.goNamed(
                    Routes.track,
                    queryParameters: const {'from': 'order'},
                  ),
                ),
                const SizedBox(height: AppSpacing.s8),
                AppButton(
                  key: const Key('placed.share'),
                  label: 'Share a sneak peek',
                  variant: AppButtonVariant.secondary,
                  onPressed: _share,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
