import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/theme/app_motion.dart';
import '../../core/utils/view_state.dart';
import '../../data/models/book.dart';
import '../../data/models/print_check.dart';
import '../../data/repositories/book_repository.dart';

/// The draft and its print check.
@immutable
class BookSummary {
  const BookSummary({required this.draft, required this.check});

  final Book draft;
  final PrintCheck check;
}

/// Drives 06: loads the current draft's print check; duplicates and
/// deletes it (delete waits out the undo window first).
class BookViewModel extends ChangeNotifier {
  BookViewModel({
    required this._books,
    this.undoWindow = AppMotion.toastVisible,
  });

  final BookRepository _books;
  final Duration undoWindow;

  ViewState<BookSummary> _state = const Loading();
  ViewState<BookSummary> get state => _state;

  /// Toast text, or null when no toast shows.
  String? _notice;
  String? get notice => _notice;

  /// True while a delete can still be undone.
  bool get deletePending => _deleteTimer != null;

  /// Set once the draft is gone; the screen leaves for Home.
  bool _deleted = false;
  bool get deleted => _deleted;

  Timer? _deleteTimer;
  Timer? _noticeTimer;
  bool _disposed = false;

  BookSummary? get _summary => switch (_state) {
    Ready(:final data) => data,
    _ => null,
  };

  Future<void> load() async {
    _state = const Loading();
    notifyListeners();
    try {
      final draft = await _books.currentDraft();
      _state = draft == null || draft.photos.isEmpty
          ? const Empty()
          : Ready(
              BookSummary(draft: draft, check: await _books.printCheck(draft)),
            );
    } on Object {
      _state = const Failed('We couldn’t load your book.');
    }
    notifyListeners();
  }

  /// "Fix 2 things to reach 100% and print with confidence."
  static String nudge(PrintCheck check) => switch (check.fixesLeft) {
    0 => 'Everything checks out. Ready when you are.',
    1 => 'Fix 1 thing to reach 100% and print with confidence.',
    final n => 'Fix $n things to reach 100% and print with confidence.',
  };

  static String headline(PrintCheck check) =>
      check.fixesLeft == 0 ? 'Print-ready' : 'Almost print-ready';

  /// Shows [message] for the toast's usual time.
  void showNotice(String message) {
    _noticeTimer?.cancel();
    _notice = message;
    _noticeTimer = Timer(undoWindow, () {
      _notice = null;
      notifyListeners();
    });
    notifyListeners();
  }

  /// Copies the draft; the copy becomes current and is shown.
  Future<void> duplicate() async {
    final summary = _summary;
    if (summary == null) return;
    await _books.duplicate(summary.draft);
    await load();
    showNotice('Copy made. You’re now editing it.');
  }

  /// Starts the undo window; the draft is deleted when it ends.
  void requestDelete() {
    if (_summary == null || deletePending) return;
    _noticeTimer?.cancel();
    _notice = 'Draft deleted';
    _deleteTimer = Timer(undoWindow, _commitDelete);
    notifyListeners();
  }

  void undoDelete() {
    _deleteTimer?.cancel();
    _deleteTimer = null;
    _notice = null;
    notifyListeners();
  }

  Future<void> _commitDelete() async {
    _deleteTimer = null;
    _notice = null;
    final summary = _summary;
    if (summary == null) return;
    await _books.delete(summary.draft);
    _deleted = true;
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _noticeTimer?.cancel();
    // Leaving mid-window still deletes, as the toast promised.
    if (_deleteTimer != null) {
      _deleteTimer?.cancel();
      final summary = _summary;
      if (summary != null) unawaited(_books.delete(summary.draft));
    }
    super.dispose();
  }
}
