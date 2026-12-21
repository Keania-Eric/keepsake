import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/photo_image.dart';
import '../../core/utils/view_state.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_fill_or_scroll.dart';
import '../../core/widgets/app_nav_bar.dart';
import '../../core/widgets/app_paper_background.dart';
import '../../core/widgets/app_state_message.dart';
import '../../data/models/book.dart';
import '../../data/models/cover_design.dart';
import '../../data/repositories/book_repository.dart';
import '../shared/save_and_leave.dart';
import 'cover_view_model.dart';
import 'widgets/cover_carousel.dart';
import 'widgets/template_details.dart';
import 'widgets/template_strip.dart';

/// 07 · Pick a cover (07b/07c: Photo wrap, full photo / above title).
class CoverScreen extends StatefulWidget {
  const CoverScreen({super.key, this.initial, this.initialMode});

  final CoverTemplate? initial;
  final PhotoWrapMode? initialMode;

  @override
  State<CoverScreen> createState() => _CoverScreenState();
}

class _CoverScreenState extends State<CoverScreen> {
  late final _vm = CoverViewModel(
    books: context.read<BookRepository>(),
    initial: widget.initial,
    initialMode: widget.initialMode,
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

  Future<void> _use() async {
    if (await _vm.use() && mounted) await context.pushNamed(Routes.format);
  }

  @override
  Widget build(BuildContext context) {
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
                  title: 'Cover style',
                  onLeading: _back,
                  onLeave: leaveAction(
                    context,
                    step: Routes.cover,
                    bookId: _vm.draftId,
                    save: _vm.use,
                  ),
                  trailing: const AppNavAction(label: '3 of 6', onTap: null),
                ),
                Expanded(
                  child: switch (_vm.state) {
                    Loading() => const SizedBox.shrink(),
                    Empty() => AppStateMessage(
                      text: 'Pick some photos first.',
                      action: 'Pick photos',
                      actionKey: const Key('cover.empty.action'),
                      onAction: () => context.goNamed(Routes.pick),
                    ),
                    Failed(:final message) => AppStateMessage(
                      text: message,
                      action: 'Try again',
                      actionKey: const Key('cover.retry'),
                      onAction: _vm.load,
                    ),
                    Ready(:final data) => _Body(
                      book: data,
                      vm: _vm,
                      onUse: _use,
                    ),
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.book, required this.vm, required this.onUse});

  final Book book;
  final CoverViewModel vm;
  final VoidCallback onUse;

  static const _headlineTop = AppSpacing.s10;
  static const _subTop = AppSpacing.s8;
  static const _carouselTop = AppSpacing.s14;
  static const _dotsTop = AppSpacing.s32;
  static const _nameTop = AppSpacing.s14;
  static const _ctaTop = AppSpacing.s24;

  /// Below this the carousel would shrink too far: the page scrolls and
  /// the carousel keeps this height.
  static const _minCarousel = 200.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final design = vm.design;
    final photo = switch (design.wrapPhoto ?? book.coverPhoto) {
      final p? => photoImage(p),
      null => null,
    };
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final carousel = CoverCarousel(
      book: book,
      design: design,
      photo: photo,
      onChanged: vm.show,
    );
    final above = <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenMargin,
          _headlineTop,
          AppSpacing.screenMargin,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pick a cover', style: text.displayL),
            const SizedBox(height: _subTop),
            Text(
              'Swipe to try styles. Every style works with both formats.',
              style: text.label.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      ),
      const SizedBox(height: _carouselTop),
    ];
    final below = <Widget>[
      const SizedBox(height: _dotsTop),
      CoverDots(count: CoverTemplate.values.length, index: vm.index),
      const SizedBox(height: _nameTop),
      TemplateDetails(design: design, onMode: vm.setMode),
      TemplateStrip(book: book, design: design, photo: photo, onTap: vm.show),
      Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenMargin,
          _ctaTop,
          AppSpacing.screenMargin,
          math.max(AppSpacing.ctaBottom, safeBottom + AppSpacing.s6),
        ),
        child: AppButton(
          key: const Key('cover.use'),
          label: 'Use ${design.template.label}',
          onPressed: vm.saving ? null : onUse,
        ),
      ),
    ];
    return AppFillOrScroll(
      above: above,
      flex: carousel,
      below: below,
      minFlexHeight: _minCarousel,
    );
  }
}
