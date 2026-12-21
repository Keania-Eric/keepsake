import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/view_state.dart';
import '../../core/widgets/app_fill_or_scroll.dart';
import '../../core/widgets/app_nav_bar.dart';
import '../../core/widgets/app_paper_background.dart';
import '../../core/widgets/app_state_message.dart';
import '../../core/widgets/app_undo_toast.dart';
import '../../data/repositories/book_repository.dart';
import '../shared/save_and_leave.dart';
import 'preview_view_model.dart';
import 'widgets/flip_book.dart';
import 'widgets/peek_panel.dart';
import 'widgets/ready_panel.dart';

/// 11 · Flip-book preview; with [peek], 11b's read-only sneak peek; with
/// [bookId], a printed book from the shelf, read-only.
class PreviewScreen extends StatefulWidget {
  const PreviewScreen({super.key, this.peek = false, this.bookId});

  final bool peek;
  final String? bookId;

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  late final _vm = PreviewViewModel(
    books: context.read<BookRepository>(),
    bookId: widget.bookId,
  );

  bool get _shelf => widget.bookId != null;

  static const _minStage = 250.0;
  static const _panelTop = AppSpacing.s56 + 4;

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

  Future<void> _close() => saveAndLeave(
    context,
    step: Routes.preview,
    bookId: _vm.book?.id,
    save: _vm.saveDraftAndLeave,
    title: 'Leave the preview?',
  );

  void _back() =>
      context.canPop() ? context.pop() : context.goNamed(Routes.home);

  Future<void> _orderCopy() async {
    final ok = await _vm.orderCopy();
    if (!mounted) return;
    if (ok) {
      context.goNamed(Routes.yourBook);
    } else {
      showAppNotice(context, 'Couldn’t copy the book. Try again.');
    }
  }

  Future<void> _fill() async {
    await context.pushNamed(Routes.pages);
    if (mounted) await _vm.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: _vm,
            builder: (context, _) {
              final header = widget.peek
                  ? const _PeekHeader()
                  : _shelf
                  ? AppNavBar(title: _vm.book?.title ?? '', onLeading: _back)
                  : AppNavBar(
                      title: 'Preview',
                      leading: AppNavLeading.close,
                      onLeading: _close,
                      trailing: AppNavAction(
                        key: const Key('preview.cover'),
                        label: 'Cover',
                        onTap: () => _vm.show(0),
                      ),
                    );
              return switch (_vm.state) {
                Loading() => const SizedBox.shrink(),
                Empty() => Column(
                  children: [
                    const SizedBox(height: AppSpacing.navTop),
                    header,
                    Expanded(
                      child: AppStateMessage(
                        text: 'There’s no book to preview yet.',
                        action: 'Pick photos',
                        actionKey: const Key('preview.empty.action'),
                        onAction: () => context.goNamed(Routes.pick),
                      ),
                    ),
                  ],
                ),
                Failed(:final message) => Column(
                  children: [
                    const SizedBox(height: AppSpacing.navTop),
                    header,
                    Expanded(
                      child: AppStateMessage(
                        text: message,
                        action: 'Try again',
                        actionKey: const Key('preview.retry'),
                        onAction: _vm.load,
                      ),
                    ),
                  ],
                ),
                Ready(:final data) => AppFillOrScroll(
                  above: [
                    const SizedBox(height: AppSpacing.navTop),
                    header,
                  ],
                  flex: FlipBook(vm: _vm, book: data),
                  minFlexHeight: _minStage,
                  below: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenMargin,
                        _panelTop,
                        AppSpacing.screenMargin,
                        AppSpacing.s24,
                      ),
                      child: _shelf
                          ? PeekPanel.shelf(
                              book: data,
                              busy: _vm.copying,
                              onOrderCopy: _orderCopy,
                            )
                          : widget.peek
                          ? PeekPanel(
                              book: data,
                              onMakeOwn: () => context.goNamed(Routes.welcome),
                            )
                          : ReadyPanel(
                              confirmed: _vm.confirmed,
                              onConfirmed: _vm.setConfirmed,
                              onContinue: () =>
                                  context.pushNamed(Routes.delivery),
                              onEdit: () => context.pushNamed(Routes.edit),
                              emptyPage: _vm.emptyPage,
                              onFill: _fill,
                            ),
                    ),
                  ],
                ),
              };
            },
          ),
        ),
      ),
    );
  }
}

/// "Keepsake" and a terracotta SNEAK PEEK tag, centred (11b).
class _PeekHeader extends StatelessWidget {
  const _PeekHeader();

  static const _tagHeight = 20.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return SizedBox(
      height: AppSpacing.navBarHeight,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: AppSpacing.s8,
        children: [
          Text('Keepsake', style: text.brandMark),
          Container(
            height: _tagHeight,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
            decoration: BoxDecoration(
              color: colors.accentTint,
              borderRadius: BorderRadius.circular(_tagHeight / 2),
            ),
            child: Center(
              widthFactor: 1,
              child: Text(
                'SNEAK PEEK',
                style: text.tag.copyWith(color: colors.accent),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
