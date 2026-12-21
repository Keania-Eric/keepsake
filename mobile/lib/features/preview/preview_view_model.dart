import '../../core/utils/view_state.dart';
import '../../data/models/book.dart';
import '../../data/models/spread.dart';
import '../shared/draft_view_model.dart';

/// One turn of the flip-book (11): covers, endpaper, spreads, colophon.
sealed class Leaf {
  const Leaf();
}

class FrontCover extends Leaf {
  const FrontCover();
}

/// Endpaper on the left, half-title on the right.
class Endpaper extends Leaf {
  const Endpaper();
}

class SpreadLeaf extends Leaf {
  const SpreadLeaf(this.spread);
  final Spread spread;
}

class Colophon extends Leaf {
  const Colophon();
}

class BackCover extends Leaf {
  const BackCover();
}

/// 11 · Flip-book preview (and 11b, the read-only sneak peek). With
/// [bookId], a book from the shelf instead of the current draft.
class PreviewViewModel extends DraftViewModel {
  PreviewViewModel({required super.books, this.bookId});

  final String? bookId;

  @override
  Future<Book?> fetch() async {
    final id = bookId;
    if (id == null) return super.fetch();
    for (final b in await books.shelf()) {
      if (b.id == id) return b;
    }
    return null;
  }

  bool _copying = false;
  bool get copying => _copying;

  /// A new draft copied from the shelf book, ready to order again; false if
  /// it couldn't be made.
  Future<bool> orderCopy() async {
    final b = book;
    if (b == null || _copying) return false;
    _copying = true;
    notifyListeners();
    try {
      await books.duplicate(b);
      return true;
    } on Object {
      return false;
    } finally {
      _copying = false;
      notifyListeners();
    }
  }

  List<Leaf> _leaves = const [];
  List<Leaf> get leaves => _leaves;

  int _index = 0;
  int get index => _index;

  /// First page with an empty photo frame, or null when every frame has one.
  int? _emptyPage;
  int? get emptyPage => _emptyPage;

  /// The "ready for print" switch: records consent, never blocks (11).
  bool _confirmed = true;
  bool get confirmed => _confirmed;

  Book? get book => switch (state) {
    Ready(:final data) => data,
    _ => null,
  };

  @override
  Future<void> load() async {
    await super.load();
    final b = book;
    if (b == null) return;
    var spreads = const <Spread>[];
    try {
      spreads = await books.spreads(b);
    } on Object {
      // The covers still preview without spreads.
    }
    final empty = spreads.indexWhere((s) => s.emptySlots > 0);
    _emptyPage = empty < 0
        ? null
        : 2 * empty + (spreads[empty].left.slots.contains(null) ? 1 : 2);
    _leaves = [
      const FrontCover(),
      const Endpaper(),
      for (final s in spreads) SpreadLeaf(s),
      const Colophon(),
      const BackCover(),
    ];
    _index = 0;
    notifyListeners();
  }

  void show(int i) {
    if (i == _index || i < 0 || i >= _leaves.length) return;
    _index = i;
    notifyListeners();
  }

  void setConfirmed(bool v) {
    _confirmed = v;
    notifyListeners();
  }

  /// "Save as draft" (11a): the draft is already stored; this re-saves it.
  Future<bool> saveDraftAndLeave() async {
    final b = book;
    return b != null && await saveDraft(b);
  }
}
