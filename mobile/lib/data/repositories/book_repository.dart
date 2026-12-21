import '../models/book.dart';
import '../models/chapter.dart';
import '../models/name_ideas.dart';
import '../models/photo.dart';
import '../models/print_check.dart';
import '../models/spread.dart';
import 'mock_data.dart';
import 'mock_spreads.dart';

/// Books the user has made. Swap [MockBookRepository] for a real one later.
abstract interface class BookRepository {
  /// Every book in shelf order, drafts last.
  Future<List<Book>> shelf();

  /// The book currently being written, if any (the newest draft).
  Future<Book?> currentDraft();

  /// Starts a new draft from picked photos and makes it current.
  Future<Book> startDraft(List<Photo> photos);

  /// The draft's photos grouped into chapters by date taken.
  Future<List<Chapter>> chapters(Book book);

  /// Title ideas and an automatic subtitle from the draft's photos.
  Future<NameIdeas> nameIdeas(Book book);

  /// Saves [book]'s title and subtitle; returns the updated book.
  Future<Book> saveTitle(Book book, {required String title, String? subtitle});

  /// Print-ready score, checks and chapter strip for [book].
  Future<PrintCheck> printCheck(Book book);

  /// The book's spreads, laid out on first ask.
  Future<List<Spread>> spreads(Book book);

  /// Stores edited spreads for [book].
  Future<void> saveSpreads(Book book, List<Spread> spreads);

  /// Stores [book] as edited (cover, format, spine text…).
  Future<Book> save(Book book);

  /// Copies [book] into a new draft, which becomes current.
  Future<Book> duplicate(Book book);

  /// Deletes the draft [book].
  Future<void> delete(Book book);

  /// The guided tour's demo (H): changes from here on are thrown away by
  /// [endDemo], so the demo book never reaches the shelf.
  Future<void> beginDemo();
  Future<void> endDemo();
}

class MockBookRepository implements BookRepository {
  MockBookRepository({DateTime Function()? clock, this.delay = Duration.zero})
    : _clock = clock ?? DateTime.now,
      _books = MockData.books((clock ?? DateTime.now)());

  final DateTime Function() _clock;
  final List<Book> _books;

  /// Artificial latency to exercise loading states.
  final Duration delay;

  // No timer when there is no delay, so fake-async tests can await calls.
  Future<void> _latency() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }

  @override
  Future<List<Book>> shelf() async {
    await _latency();
    return List.unmodifiable(_books);
  }

  @override
  Future<Book?> currentDraft() async {
    await _latency();
    for (final b in _books.reversed) {
      if (b.status == BookStatus.draft) return b;
    }
    return null;
  }

  @override
  Future<Book> startDraft(List<Photo> photos) async {
    await _latency();
    final draft = MockData.newDraft(photos, _clock());
    _books.add(draft);
    return draft;
  }

  @override
  Future<List<Chapter>> chapters(Book book) async {
    await _latency();
    return MockData.chapters(book.photos.length);
  }

  @override
  Future<NameIdeas> nameIdeas(Book book) async {
    await _latency();
    return MockData.nameIdeas;
  }

  @override
  Future<Book> saveTitle(
    Book book, {
    required String title,
    String? subtitle,
  }) async {
    await _latency();
    final saved = book.copyWith(title: title, subtitle: subtitle);
    final i = _books.indexWhere((b) => b.id == book.id);
    if (i >= 0) _books[i] = saved;
    return saved;
  }

  final _spreads = <String, List<Spread>>{};

  (List<Book>, Map<String, List<Spread>>)? _checkpoint;

  @override
  Future<void> beginDemo() async {
    _checkpoint = (List.of(_books), Map.of(_spreads));
  }

  @override
  Future<void> endDemo() async {
    final c = _checkpoint;
    if (c == null) return;
    _books
      ..clear()
      ..addAll(c.$1);
    _spreads
      ..clear()
      ..addAll(c.$2);
    _checkpoint = null;
  }

  @override
  Future<List<Spread>> spreads(Book book) async {
    await _latency();
    return _spreads[book.id] ??= MockSpreads.forBook(book);
  }

  @override
  Future<void> saveSpreads(Book book, List<Spread> spreads) async {
    await _latency();
    _spreads[book.id] = List.unmodifiable(spreads);
  }

  @override
  Future<Book> save(Book book) async {
    await _latency();
    final i = _books.indexWhere((b) => b.id == book.id);
    if (i >= 0) _books[i] = book;
    return book;
  }

  @override
  Future<PrintCheck> printCheck(Book book) async {
    await _latency();
    return MockData.printCheck(
      book,
      MockData.chapters(book.photos.length),
      laid: _spreads[book.id] ?? MockSpreads.forBook(book),
    );
  }

  @override
  Future<Book> duplicate(Book book) async {
    await _latency();
    final copy = MockData.copyOf(book, _clock());
    _books.add(copy);
    return copy;
  }

  @override
  Future<void> delete(Book book) async {
    await _latency();
    _books.removeWhere((b) => b.id == book.id);
  }
}
