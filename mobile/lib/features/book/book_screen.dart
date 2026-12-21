import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/assets.dart';
import '../../core/utils/links.dart';
import '../../core/utils/view_state.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_nav_bar.dart';
import '../../core/widgets/app_paper_background.dart';
import '../../core/widgets/app_state_message.dart';
import '../../core/widgets/app_undo_toast.dart';
import '../../data/repositories/book_repository.dart';
import 'book_view_model.dart';
import 'widgets/book_content.dart';
import 'widgets/more_menu.dart';

/// 06 · Your book: cover, print-ready score, checklist and chapter strip;
/// "…" opens the More menu (06a).
class BookScreen extends StatefulWidget {
  const BookScreen({super.key});

  @override
  State<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends State<BookScreen> {
  late final _vm = BookViewModel(books: context.read<BookRepository>())
    ..addListener(_onChange);

  @override
  void initState() {
    super.initState();
    _vm.load();
  }

  void _onChange() {
    if (_vm.deleted && mounted) context.goNamed(Routes.home);
  }

  void _back() =>
      context.canPop() ? context.pop() : context.goNamed(Routes.home);

  Future<void> _more() async {
    final action = await showMoreMenu(context);
    if (!mounted || action == null) return;
    switch (action) {
      case MoreAction.rename:
        await context.pushNamed(
          Routes.name,
          queryParameters: const {'rename': '1'},
        );
        if (mounted) await _vm.load();
      case MoreAction.preview:
        await context.pushNamed(Routes.preview);
      case MoreAction.duplicate:
        await _vm.duplicate();
      case MoreAction.share:
        await Clipboard.setData(ClipboardData(text: AppLinks.sneakPeek));
        _vm.showNotice('Sneak-peek link copied');
      case MoreAction.delete:
        _vm.requestDelete();
    }
  }

  @override
  void dispose() {
    _vm
      ..removeListener(_onChange)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          bottom: false,
          child: ListenableBuilder(
            listenable: _vm,
            builder: (context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.navTop),
                AppNavBar(
                  title: 'Your book',
                  onLeading: _back,
                  trailing: _vm.state is Ready
                      ? AppNavIconAction(
                          key: const Key('book.more'),
                          icon: AppIcons.more,
                          semanticLabel: 'More',
                          onTap: _more,
                        )
                      : null,
                ),
                Expanded(
                  child: switch (_vm.state) {
                    Loading() => const SizedBox.shrink(),
                    Empty() => AppStateMessage(
                      text: 'Pick some photos first.',
                      action: 'Pick photos',
                      actionKey: const Key('book.empty.action'),
                      onAction: () => context.goNamed(Routes.pick),
                    ),
                    Failed(:final message) => AppStateMessage(
                      text: message,
                      action: 'Try again',
                      actionKey: const Key('book.retry'),
                      onAction: _vm.load,
                    ),
                    Ready(:final data) => Stack(
                      children: [
                        Positioned.fill(
                          child: BookContent(
                            summary: data,
                            onSwap: () => context.pushNamed(
                              Routes.edit,
                              queryParameters: const {'tab': 'adjust'},
                            ),
                            onAddSpine: () => context.pushNamed(Routes.format),
                            onSpread: (_) => context.pushNamed(Routes.pages),
                            onFill: () => context.pushNamed(Routes.pages),
                          ),
                        ),
                        Positioned(
                          left: AppSpacing.s16,
                          right: AppSpacing.s16,
                          bottom: AppSpacing.s8,
                          child: AppUndoToast(
                            key: const Key('book.toast'),
                            visible: _vm.notice != null,
                            message: _vm.notice ?? '',
                            onUndo: _vm.deletePending ? _vm.undoDelete : null,
                          ),
                        ),
                      ],
                    ),
                  },
                ),
                if (_vm.state is Ready)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.screenMargin,
                      AppSpacing.s16,
                      AppSpacing.screenMargin,
                      math.max(
                        AppSpacing.ctaBottom,
                        safeBottom + AppSpacing.s6,
                      ),
                    ),
                    child: AppButton(
                      key: const Key('book.choose'),
                      label: 'Choose format & cover',
                      onPressed: _vm.deletePending
                          ? null
                          : () => context.pushNamed(Routes.cover),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
