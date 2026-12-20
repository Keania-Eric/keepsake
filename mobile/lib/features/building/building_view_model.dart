import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../core/theme/app_motion.dart';
import '../../core/utils/view_state.dart';
import '../../data/models/book.dart';
import '../../data/models/chapter.dart';
import '../../data/repositories/book_repository.dart';

enum ChapterProgress { done, placing, queued }

/// The draft being built and its chapters.
@immutable
class BuildPlan {
  const BuildPlan({required this.draft, required this.chapters});

  final Book draft;
  final List<Chapter> chapters;

  int get total => draft.photos.length;
}

/// Drives 04: places one photo per [step], then reports [finished].
class BuildingViewModel extends ChangeNotifier {
  BuildingViewModel({
    required this._books,
    this.step = AppMotion.buildStep,
    this.onChapterDone,
  });

  final BookRepository _books;
  final Duration step;

  /// Fires as each chapter completes (light haptic).
  final VoidCallback? onChapterDone;

  ViewState<BuildPlan> _state = const Loading();
  ViewState<BuildPlan> get state => _state;

  int _placed = 0;

  /// Photos already placed.
  int get placed => _placed;

  bool get finished => switch (_state) {
    Ready(:final data) => _placed >= data.total,
    _ => false,
  };

  Timer? _timer;

  /// Loads the current draft. With [startAt] the build is frozen at that
  /// many placed photos (previews, goldens); otherwise it runs.
  Future<void> load({int? startAt}) async {
    try {
      final draft = await _books.currentDraft();
      if (draft == null || draft.photos.isEmpty) {
        _state = const Empty();
      } else {
        final plan = BuildPlan(
          draft: draft,
          chapters: await _books.chapters(draft),
        );
        _state = Ready(plan);
        _placed = math.min(startAt ?? 0, plan.total);
        if (startAt == null) _run(plan);
      }
    } on Object {
      _state = const Failed('We couldn’t build your book.');
    }
    notifyListeners();
  }

  void _run(BuildPlan plan) {
    _timer = Timer.periodic(step, (t) {
      _placed++;
      if (_chapterEnds(plan).contains(_placed)) onChapterDone?.call();
      if (_placed >= plan.total) t.cancel();
      notifyListeners();
    });
  }

  static Iterable<int> _chapterEnds(BuildPlan plan) sync* {
    var end = 0;
    for (final c in plan.chapters) {
      end += c.photoCount;
      yield end;
    }
  }

  /// "Placing photo 17 of 34 · 16 pages so far": one photo per page while
  /// placing; the finished book's page count (06: 32 for 34) at the end.
  String counter(BuildPlan plan) => finished
      ? 'All ${plan.total} photos placed · ${plan.draft.pageCount} pages'
      : 'Placing photo ${_placed + 1} of ${plan.total} · '
            '$_placed ${_placed == 1 ? 'page' : 'pages'} so far';

  double progress(BuildPlan plan) => _placed / plan.total;

  /// State of each chapter at the current count.
  List<ChapterProgress> chapterStates(BuildPlan plan) {
    var start = 0;
    return [
      for (final c in plan.chapters)
        () {
          final end = start + c.photoCount;
          final s = _placed >= end
              ? ChapterProgress.done
              : _placed >= start
              ? ChapterProgress.placing
              : ChapterProgress.queued;
          start = end;
          return s;
        }(),
    ];
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
