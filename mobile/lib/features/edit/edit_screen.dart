import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/view_state.dart';
import '../../core/widgets/app_nav_bar.dart';
import '../../core/widgets/app_paper_background.dart';
import '../../core/widgets/app_state_message.dart';
import '../../data/repositories/book_repository.dart';
import '../shared/save_and_leave.dart';
import '../tour/tour_controller.dart';
import '../tour/tour_layer.dart';
import 'edit_view_model.dart';
import 'widgets/add_photo_sheet.dart';
import 'widgets/editor_body.dart';

/// 09 · Edit a spread: swipe between spreads, pick a layout, adjust a photo
/// and caption the page. Done → /pages.
class EditScreen extends StatefulWidget {
  const EditScreen({
    super.key,
    this.spread = 0,
    this.tab = EditTab.layout,
    this.autofocusCaption = true,
    this.popOnDone = false,
  });

  final int spread;
  final EditTab tab;

  /// Off in goldens, where no keyboard is drawn.
  final bool autofocusCaption;

  /// Opened from All pages (10): Done goes back there.
  final bool popOnDone;

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  late final _vm = EditViewModel(
    books: context.read<BookRepository>(),
    initialSpread: widget.spread,
    initialTab: widget.tab,
  );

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

  void _back() =>
      context.canPop() ? context.pop() : context.goNamed(Routes.yourBook);

  Future<void> _done() async {
    if (!await _vm.done() || !mounted) return;
    if (widget.popOnDone && context.canPop()) {
      context.pop();
    } else {
      await context.pushNamed(Routes.pages);
    }
  }

  Future<void> _addPhoto(int slot) async {
    final asset = await showAddPhotoSheet(
      context,
      photos: _vm.pickable,
      onPage: _vm.isOnPage,
    );
    if (asset != null && mounted) _vm.place(asset, slot: slot);
  }

  @override
  Widget build(BuildContext context) {
    // Read before Scaffold, which consumes the inset for its body.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      body: TourLayer(
        stage: TourStage.edit,
        child: AppPaperBackground(
          child: SafeArea(
            bottom: false,
            child: ListenableBuilder(
              listenable: _vm,
              builder: (context, _) {
                final s = _vm.spread;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSpacing.navTop),
                    AppNavBar(
                      title: s == null
                          ? 'Edit'
                          : 'Pages ${s.number}–${s.number + 1}',
                      onLeading: _back,
                      onLeave: leaveAction(
                        context,
                        step: Routes.edit,
                        bookId: _vm.draftId,
                        save: _vm.done,
                      ),
                      trailing: s == null
                          ? null
                          : TourTarget(
                              id: 'edit.done',
                              child: AppNavAction(
                                key: const Key('edit.done'),
                                label: 'Done',
                                emphasized: true,
                                onTap: _done,
                              ),
                            ),
                    ),
                    Expanded(
                      child: switch (_vm.state) {
                        Loading() => const SizedBox.shrink(),
                        Empty() => AppStateMessage(
                          text: 'Pick some photos first.',
                          action: 'Pick photos',
                          actionKey: const Key('edit.empty.action'),
                          onAction: () => context.goNamed(Routes.pick),
                        ),
                        Failed(:final message) => AppStateMessage(
                          text: message,
                          action: 'Try again',
                          actionKey: const Key('edit.retry'),
                          onAction: _vm.load,
                        ),
                        Ready() =>
                          s == null
                              ? const SizedBox.shrink()
                              : EditorBody(
                                  vm: _vm,
                                  keyboard: keyboard,
                                  onEmpty: _addPhoto,
                                  autofocusCaption: widget.autofocusCaption,
                                ),
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
