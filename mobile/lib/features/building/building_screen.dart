import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_book.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/view_state.dart';
import '../../core/widgets/app_paper_background.dart';
import '../../core/widgets/app_state_message.dart';
import '../../core/widgets/cards/app_chapter_list.dart';
import '../../data/repositories/book_repository.dart';
import 'building_view_model.dart';
import 'widgets/book_assembly.dart';
import 'widgets/book_assembly_loop.dart';
import 'widgets/building_progress_line.dart';

/// 04 · Building your book. Places the draft's photos one by one, then
/// moves on to /name by itself.
class BuildingScreen extends StatefulWidget {
  const BuildingScreen({super.key, this.frozenAt, this.frozenPose});

  /// Freezes the build at this many placed photos (goldens, previews).
  final int? frozenAt;

  /// With [frozenAt]: the book frame to show instead of the loop.
  final BookPose? frozenPose;

  @override
  State<BuildingScreen> createState() => _BuildingScreenState();
}

class _BuildingScreenState extends State<BuildingScreen> {
  late final _vm = BuildingViewModel(
    books: context.read<BookRepository>(),
    onChapterDone: HapticFeedback.lightImpact,
  )..addListener(_onChange);

  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _vm.load(startAt: widget.frozenAt);
  }

  void _onChange() {
    if (!_vm.finished || _leaving || widget.frozenAt != null) return;
    _leaving = true;
    Future<void>.delayed(AppMotion.buildHold, () {
      if (mounted) context.pushReplacementNamed(Routes.name);
    });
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
    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: _vm,
            builder: (context, _) => switch (_vm.state) {
              Loading() => const SizedBox.shrink(),
              Empty() => AppStateMessage(
                text: 'Pick some photos first.',
                action: 'Pick photos',
                actionKey: const Key('building.empty.action'),
                onAction: () => context.goNamed(Routes.pick),
              ),
              Failed(:final message) => AppStateMessage(
                text: message,
                action: 'Try again',
                actionKey: const Key('building.retry'),
                onAction: () => _vm.load(),
              ),
              Ready(:final data) => _Content(
                vm: _vm,
                plan: data,
                frozenPose: widget.frozenPose,
              ),
            },
          ),
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.vm, required this.plan, this.frozenPose});

  final BuildingViewModel vm;
  final BuildPlan plan;
  final BookPose? frozenPose;

  /// Book position in its stage; puts the board top at y 170 in the
  /// 390×844 frame, as in Figma (74 below the stage top).
  static const _bookBias = 0.8;

  /// Off-scale gaps measured on 04: status area to eyebrow, and counter
  /// to progress line (both 30).
  static const _eyebrowTop = AppSpacing.s24 + AppSpacing.s6;
  static const _progressGap = AppSpacing.s32 - AppSpacing.s2;

  /// Below this the book scales down rather than squeezing the text.
  static const _bookMinHeight = AppSpacing.s56 * 2;

  String _captionFor(int index) {
    var end = 0;
    for (final c in plan.chapters) {
      end += c.photoCount;
      if (index < end) return c.title;
    }
    return plan.chapters.last.title;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final states = vm.chapterStates(plan);
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: _eyebrowTop),
              Text(
                'STEP 2 OF 5',
                textAlign: TextAlign.center,
                style: text.eyebrow.copyWith(color: colors.textTertiary),
              ),
              const SizedBox(height: AppSpacing.s4),
              Expanded(
                child: ColoredBox(
                  color: AppBook.stage,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenMargin,
                      AppSpacing.s24,
                      AppSpacing.screenMargin,
                      AppSpacing.s6,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minHeight: _bookMinHeight,
                            ),
                            child: Align(
                              alignment: const Alignment(0, _bookBias),
                              child: frozenPose != null
                                  ? BookAssembly(pose: frozenPose!)
                                  : BookAssemblyLoop(
                                      photos: [
                                        for (final p in plan.draft.photos)
                                          p.asset,
                                      ],
                                      captionFor: _captionFor,
                                      fill: vm.progress(plan),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s24),
                        Semantics(
                          header: true,
                          child: Text(
                            'Your book is taking shape',
                            textAlign: TextAlign.center,
                            style: text.displayL,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s10),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            vm.counter(plan),
                            key: const Key('building.counter'),
                            textAlign: TextAlign.center,
                            style: text.body.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: _progressGap),
                        BuildingProgressLine(value: vm.progress(plan)),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenMargin,
                  AppSpacing.s10,
                  AppSpacing.screenMargin,
                  AppSpacing.s6,
                ),
                child: AppChapterList(
                  animate: true,
                  chapters: [
                    for (final (i, c) in plan.chapters.indexed)
                      AppChapter(
                        name: c.title,
                        detail: '${c.photoCount} photos',
                        state: switch (states[i]) {
                          ChapterProgress.done => AppChapterState.done,
                          ChapterProgress.placing => AppChapterState.placing,
                          ChapterProgress.queued => AppChapterState.queued,
                        },
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s40,
                  AppSpacing.s4,
                  AppSpacing.s40,
                  AppSpacing.s4,
                ),
                child: Text(
                  'Sorted by the date each photo was taken. You can rename '
                  'chapters later.',
                  textAlign: TextAlign.center,
                  style: text.caption.copyWith(color: colors.textFaint),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
