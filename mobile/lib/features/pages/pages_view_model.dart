import 'dart:async';

import '../../core/theme/app_motion.dart';
import '../../core/utils/view_state.dart';
import '../../data/models/book.dart';
import '../../data/models/spread.dart';
import '../../data/repositories/price_repository.dart';
import '../shared/draft_view_model.dart';

/// Which part of a spread the remove sheet takes out (10c).
enum RemovePart { left, right, both }

/// 10 · All pages: the spread grid, reorder, remove with undo, add pages.
class PagesViewModel extends DraftViewModel {
  PagesViewModel({
    required super.books,
    required this.prices,
    this.undoWindow = AppMotion.toastVisible,
  });

  final Duration undoWindow;
  final PriceRepository prices;

  static const minPages = 24;
  static const maxPages = 60;

  /// Each 2 pages beyond the included ones (10's footer).
  int get pricePerPair => prices.latest.extraPair;

  List<Spread> _spreads = const [];
  List<Spread> get spreads => _spreads;

  int get pageCount => _spreads.length * 2;
  bool get canRemoveSpread => pageCount - 2 >= minPages;
  bool get canAdd => pageCount + 2 <= maxPages;

  /// Title spread and the closing spread stay put.
  bool canMove(int i) => i > 0 && i < _spreads.length;
  bool canRemove(int i) => i > 0 && i < _spreads.length - 1;

  static const spreadsPerSection = 4;

  /// Header above spread [i] when it starts a section, else null. Sections
  /// are positional (four spreads each), named after the book's chapters in
  /// order, so headers stay put while spreads move (10e).
  String? sectionAt(int i) {
    if (i % spreadsPerSection != 0) return null;
    final names = <String>[];
    for (final s in _spreads.skip(1)) {
      if (s.chapter.isNotEmpty && !names.contains(s.chapter)) {
        names.add(s.chapter);
      }
    }
    if (names.isEmpty) return '';
    return names[(i ~/ spreadsPerSection).clamp(0, names.length - 1)];
  }

  String? _notice;
  String? get notice => _notice;
  List<Spread>? _undo;
  bool get canUndo => _undo != null;
  Timer? _timer;

  @override
  Future<void> load() async {
    await prices.refresh();
    await super.load();
    final b = _book;
    if (b == null) return;
    try {
      _spreads = await books.spreads(b);
    } on Object {
      _spreads = const [];
    }
    notifyListeners();
  }

  Book? get _book => switch (state) {
    Ready(:final data) => data,
    _ => null,
  };

  /// Moves the spread at [from] so it lands at [to].
  void move(int from, int to) {
    if (!canMove(from) || from == to) return;
    final target = to.clamp(1, _spreads.length - 1);
    final next = [..._spreads];
    final s = next.removeAt(from);
    next.insert(target, s);
    _commit(next);
  }

  /// Removes one page (later pages shift back, a blank page ends the book)
  /// or the whole spread.
  void remove(int i, RemovePart part) {
    if (!canRemove(i)) return;
    if (part == RemovePart.both && !canRemoveSpread) return;
    final before = _spreads;
    final s = _spreads[i];
    final List<Spread> next;
    final String message;
    if (part == RemovePart.both) {
      next = [..._spreads]..removeAt(i);
      message = 'Pages ${s.number}–${s.number + 1} removed';
    } else {
      final pages = [
        for (final sp in _spreads) ...[sp.left, sp.right],
      ];
      final at = (i * 2) + (part == RemovePart.left ? 0 : 1);
      pages
        ..removeAt(at)
        ..add(const BookPage(layout: PageLayout.text));
      next = [
        for (var k = 0; k < _spreads.length; k++)
          Spread(
            number: k * 2 + 1,
            chapter: _spreads[k].chapter,
            left: pages[k * 2],
            right: pages[k * 2 + 1],
          ),
      ];
      message = 'Page ${s.number + (part == RemovePart.left ? 0 : 1)} removed';
    }
    _commit(next);
    _undo = before;
    _show(message);
  }

  void undo() {
    final u = _undo;
    if (u == null) return;
    _commit(u);
    _undo = null;
    _timer?.cancel();
    _notice = null;
    notifyListeners();
  }

  /// "+ Add 2 pages": a blank spread before the closing one.
  void addPages() {
    if (!canAdd) return;
    final next = [..._spreads];
    final last = next.isEmpty ? '' : next.last.chapter;
    next.insert(
      next.isEmpty ? 0 : next.length - 1,
      Spread(
        number: 0,
        chapter: last,
        left: const BookPage(layout: PageLayout.fullBleed, slots: [null]),
        right: const BookPage(layout: PageLayout.fullBleed, slots: [null]),
      ),
    );
    _commit(next);
  }

  Future<bool> done() async {
    final b = _book;
    if (b == null) return false;
    await books.saveSpreads(b, _spreads);
    return saveDraft(b.copyWith(pageCount: pageCount));
  }

  void _commit(List<Spread> next) {
    _spreads = [for (final (k, s) in next.indexed) s.renumbered(k)];
    final b = _book;
    if (b != null) {
      final edited = b.copyWith(pageCount: pageCount);
      replaceDraft(edited);
      unawaited(books.saveSpreads(edited, _spreads));
    }
    notifyListeners();
  }

  void _show(String message) {
    _timer?.cancel();
    _notice = message;
    _timer = Timer(undoWindow, () {
      _notice = null;
      _undo = null;
      _timer = null;
      notifyListeners();
    });
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
