import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/view_state.dart';
import '../../core/widgets/app_bin.dart';
import '../../core/widgets/app_nav_bar.dart';
import '../../core/widgets/app_paper_background.dart';
import '../../core/widgets/app_state_message.dart';
import '../../core/widgets/app_undo_toast.dart';
import '../../data/models/book.dart';
import '../../data/models/spread.dart';
import '../../data/repositories/book_repository.dart';
import '../../data/repositories/price_repository.dart';
import '../shared/save_and_leave.dart';
import '../tour/tour_controller.dart';
import '../tour/tour_layer.dart';
import 'pages_view_model.dart';
import 'widgets/bin_target.dart';
import 'widgets/drag_ghost.dart';
import 'widgets/pages_footer.dart';
import 'widgets/pages_grid.dart';
import 'widgets/remove_sheet.dart';

/// 10 · All pages: every spread at a glance. Tap to edit, hold and drag to
/// reorder or drop on the bin to remove. Done → /preview.
class PagesScreen extends StatefulWidget {
  const PagesScreen({super.key});

  @override
  State<PagesScreen> createState() => _PagesScreenState();
}

class _PagesScreenState extends State<PagesScreen> {
  late final _vm = PagesViewModel(
    books: context.read<BookRepository>(),
    prices: context.read<PriceRepository>(),
  );
  int? _dragging;

  /// Finger position while a spread is lifted (global coordinates).
  final _pointer = ValueNotifier<Offset?>(null);
  final _stackKey = GlobalKey();

  static const _toastGap = 13.0;
  static const _headTop = AppSpacing.s4;
  static const _sublineGap = 3.0;
  static const _gridTop = AppSpacing.s14 + 1;

  @override
  void initState() {
    super.initState();
    _vm.load();
  }

  @override
  void dispose() {
    _vm.dispose();
    _pointer.dispose();
    super.dispose();
  }

  void _back() =>
      context.canPop() ? context.pop() : context.goNamed(Routes.yourBook);

  Future<void> _done() async {
    if (await _vm.done() && mounted) await context.pushNamed(Routes.preview);
  }

  Future<void> _open(int i) async {
    await context.pushNamed(
      Routes.edit,
      queryParameters: {'spread': '$i', 'from': Routes.pages},
    );
    if (mounted) await _vm.load();
  }

  /// T3: holding a spread completes step 1; letting go short of the bin
  /// goes back to it.
  void _drag(int? i) {
    final tour = context.read<TourController>();
    if (i != null) {
      tour.reached('pages.spread');
    } else {
      tour.stepBack('pages.bin');
    }
    if (i == null) _pointer.value = null;
    setState(() => _dragging = i);
  }

  Future<void> _remove(int i) async {
    if (_vm.state case Ready(:final data)) {
      final part = await showRemoveSheet(
        context,
        spread: _vm.spreads[i],
        book: data,
        canRemoveSpread: _vm.canRemoveSpread,
      );
      if (part != null && mounted) _vm.remove(i, part);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return Scaffold(
      body: TourLayer(
        stage: TourStage.pages,
        child: AppPaperBackground(
          child: ListenableBuilder(
            listenable: _vm,
            builder: (context, _) {
              final state = _vm.state;
              return Stack(
                key: _stackKey,
                children: [
                  SafeArea(
                    bottom: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: AppSpacing.navTop),
                        AppNavBar(
                          title: 'All pages',
                          onLeading: _back,
                          onLeave: leaveAction(
                            context,
                            step: Routes.pages,
                            bookId: _vm.draftId,
                            save: _vm.done,
                          ),
                          trailing: state is Ready
                              ? TourTarget(
                                  id: 'pages.done',
                                  child: AppNavAction(
                                    key: const Key('pages.done'),
                                    label: 'Done',
                                    emphasized: true,
                                    onTap: _done,
                                  ),
                                )
                              : null,
                        ),
                        Expanded(
                          child: switch (state) {
                            Loading() => const SizedBox.shrink(),
                            Empty() => AppStateMessage(
                              text: 'Pick some photos first.',
                              action: 'Pick photos',
                              actionKey: const Key('pages.empty.action'),
                              onAction: () => context.goNamed(Routes.pick),
                            ),
                            Failed(:final message) => AppStateMessage(
                              text: message,
                              action: 'Try again',
                              actionKey: const Key('pages.retry'),
                              onAction: _vm.load,
                            ),
                            Ready(:final data) => Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    AppSpacing.s16,
                                    _headTop,
                                    AppSpacing.s16,
                                    0,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${_vm.pageCount} pages',
                                        key: const Key('pages.title'),
                                        style: text.displayCount,
                                      ),
                                      const SizedBox(height: _sublineGap),
                                      Text(
                                        'Tap to edit. Hold and drag to reorder '
                                        'or remove.',
                                        style: text.fieldLabel.copyWith(
                                          color: colors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: _gridTop),
                                Expanded(
                                  child: Stack(
                                    children: [
                                      PagesGrid(
                                        vm: _vm,
                                        book: data,
                                        onOpen: _open,
                                        onDrag: _drag,
                                        onMove: (p) => _pointer.value = p,
                                      ),
                                      Positioned(
                                        left: AppSpacing.s16,
                                        right: AppSpacing.s16,
                                        bottom: _toastGap,
                                        child: AppUndoToast(
                                          key: const Key('pages.toast'),
                                          visible: _vm.notice != null,
                                          message: _vm.notice ?? '',
                                          onUndo: _vm.canUndo ? _vm.undo : null,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                PagesFooter(
                                  pages: _vm.pageCount,
                                  pricePerPair: _vm.pricePerPair,
                                ),
                              ],
                            ),
                          },
                        ),
                      ],
                    ),
                  ),
                  if ((_dragging, state) case (final int i, Ready(:final data)))
                    _ghost(_vm.spreads[i], data),
                  if (_dragging case final int i)
                    BinTarget(
                      state: _vm.canRemove(i)
                          ? AppBinState.idle
                          : AppBinState.faded,
                      onDrop: (k) {
                        setState(() => _dragging = null);
                        context.read<TourController>().reached('pages.bin');
                        if (_vm.canRemove(k)) _remove(k);
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// The lifted spread, under the bin (10a/10b).
  Widget _ghost(Spread spread, Book book) => Positioned.fill(
    child: LayoutBuilder(
      builder: (context, c) => ValueListenableBuilder<Offset?>(
        valueListenable: _pointer,
        builder: (context, global, _) {
          final box = _stackKey.currentContext?.findRenderObject();
          if (global == null || box is! RenderBox) {
            return const SizedBox.shrink();
          }
          return Stack(
            children: [
              DragGhost(
                spread: spread,
                book: book,
                width:
                    (c.maxWidth - AppSpacing.s16 * 2 - PagesGrid.columnGap) / 2,
                pointer: box.globalToLocal(global),
              ),
            ],
          );
        },
      ),
    ),
  );
}
