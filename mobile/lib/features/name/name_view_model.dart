import 'package:flutter/foundation.dart';

import '../../core/utils/view_state.dart';
import '../../data/models/book.dart';
import '../../data/models/name_ideas.dart';
import '../../data/repositories/book_repository.dart';

/// The draft being named and the suggestions for it.
@immutable
class NamePlan {
  const NamePlan({required this.draft, required this.ideas});

  final Book draft;
  final NameIdeas ideas;
}

/// Drives 05: loads the draft and its title ideas, then saves the title.
class NameViewModel extends ChangeNotifier {
  NameViewModel({required this._books});

  /// Handoff: "Max 30 characters".
  static const maxTitle = 30;

  final BookRepository _books;

  ViewState<NamePlan> _state = const Loading();
  ViewState<NamePlan> get state => _state;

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

  Future<void> load() async {
    _state = const Loading();
    notifyListeners();
    try {
      final draft = await _books.currentDraft();
      _state = draft == null || draft.photos.isEmpty
          ? const Empty()
          : Ready(NamePlan(draft: draft, ideas: await _books.nameIdeas(draft)));
    } on Object {
      _state = const Failed('We couldn’t load your book.');
    }
    notifyListeners();
  }

  /// A title can be saved once it has something besides spaces.
  static bool canSave(String title) => title.trim().isNotEmpty;

  /// Saves [title] with the automatic subtitle. Returns false (and saves
  /// nothing) if the title is blank, already saving or not loaded.
  Future<bool> save(String title) async {
    final plan = switch (_state) {
      Ready(:final data) => data,
      _ => null,
    };
    if (plan == null || _saving || !canSave(title)) return false;
    _saving = true;
    notifyListeners();
    try {
      await _books.saveTitle(
        plan.draft,
        title: title.trim(),
        subtitle: plan.ideas.subtitle,
      );
      return true;
    } on Object {
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
