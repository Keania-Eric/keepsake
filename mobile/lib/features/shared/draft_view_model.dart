import 'package:flutter/foundation.dart';

import '../../core/utils/view_state.dart';
import '../../data/models/book.dart';
import '../../data/repositories/book_repository.dart';

/// Base for screens that edit the current draft (07–10): loads it, guards
/// against notifying after dispose, and saves edits back.
abstract class DraftViewModel extends ChangeNotifier {
  DraftViewModel({required this._books});

  final BookRepository _books;

  @protected
  BookRepository get books => _books;

  ViewState<Book> _state = const Loading();
  ViewState<Book> get state => _state;

  /// The loaded draft's id; null until it's in.
  String? get draftId => switch (_state) {
    Ready(:final data) => data.id,
    _ => null,
  };

  bool _saving = false;
  bool get saving => _saving;

  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  /// The book this screen works on: the current draft unless overridden.
  @protected
  Future<Book?> fetch() => _books.currentDraft();

  /// Called once the draft is in, before listeners hear about it.
  @protected
  void onLoaded(Book draft) {}

  Future<void> load() async {
    _state = const Loading();
    notifyListeners();
    try {
      final draft = await fetch();
      if (draft == null || draft.photos.isEmpty) {
        _state = const Empty();
      } else {
        onLoaded(draft);
        _state = Ready(draft);
      }
    } on Object {
      _state = const Failed('We couldn’t load your book.');
    }
    notifyListeners();
  }

  /// Stores [edited]; true on success.
  @protected
  Future<bool> saveDraft(Book edited) async {
    if (_saving) return false;
    _saving = true;
    notifyListeners();
    try {
      final saved = await _books.save(edited);
      _state = Ready(saved);
      return true;
    } on Object {
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  /// Replaces the loaded draft without saving (live edits).
  @protected
  void replaceDraft(Book draft) {
    _state = Ready(draft);
    notifyListeners();
  }
}
