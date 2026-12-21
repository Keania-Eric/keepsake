import 'package:flutter/foundation.dart';

import '../../core/utils/view_state.dart';
import '../../data/models/book.dart';
import '../../data/models/photo.dart';
import '../../data/photos/photo_source.dart';
import '../../data/repositories/book_repository.dart';
import '../../data/repositories/photo_repository.dart';

enum PickerTab { photos, collections }

class PickerViewModel extends ChangeNotifier {
  PickerViewModel({
    required this._photos,
    required this._books,
    List<Photo> initialSelection = const [],
  }) {
    _select(initialSelection);
  }

  final PhotoRepository _photos;
  final BookRepository _books;

  /// Handoff: ask for 20 to 60 photos.
  static const minPhotos = 20;
  static const maxPhotos = 60;

  ViewState<List<Photo>> _state = const Loading();
  ViewState<List<Photo>> get state => _state;

  PickerTab _tab = PickerTab.photos;
  PickerTab get tab => _tab;

  final List<Photo> _selected = [];
  final Map<String, int> _order = {};
  bool _adding = false;

  List<Photo> get selected => List.unmodifiable(_selected);
  int get count => _selected.length;
  bool get atLimit => count >= maxPhotos;
  bool get canAdd => count >= minPhotos && count <= maxPhotos && !_adding;

  /// 1-based selection order, or null when [photo] is not selected.
  int? orderOf(Photo photo) => _order[photo.id];

  /// iOS picker title.
  String get title => switch (count) {
    0 => 'Select Photos',
    1 => '1 Photo Selected',
    _ => '$count Photos Selected',
  };

  Future<void> load() async {
    _state = const Loading();
    notifyListeners();
    try {
      final photos = await _photos.recent();
      _state = photos.isEmpty ? const Empty() : Ready(photos);
    } on PhotoAccessDenied {
      _state = const Failed(accessDenied);
    } on Object {
      _state = const Failed('We couldn’t open your photos.');
    }
    notifyListeners();
  }

  static const accessDenied =
      'Allow Keepsake to see your photos in Settings, then come back.';

  /// Shows [photos] instead of the library: the demo photos behind the tour
  /// prompt and during the tour, so neither asks for photo access.
  void showPhotos(List<Photo> photos) {
    _state = Ready(photos);
    notifyListeners();
  }

  void showTab(PickerTab tab) {
    if (tab == _tab) return;
    _tab = tab;
    notifyListeners();
  }

  /// Tap toggles. Past the limit, unselected photos ignore taps.
  void toggle(Photo photo) {
    if (_order.containsKey(photo.id)) {
      _selected.remove(photo);
    } else if (!atLimit) {
      _selected.add(photo);
    } else {
      return;
    }
    _reindex();
    notifyListeners();
  }

  /// Replaces the selection (the demo tour's 34 photos).
  void replaceSelection(List<Photo> photos) {
    _select(photos);
    notifyListeners();
  }

  /// Starts a draft from the selection; null when it can't add yet.
  Future<Book?> add() async {
    if (!canAdd) return null;
    _adding = true;
    notifyListeners();
    try {
      return await _books.startDraft(selected);
    } finally {
      _adding = false;
      notifyListeners();
    }
  }

  void _select(List<Photo> photos) {
    _selected
      ..clear()
      ..addAll(photos.take(maxPhotos));
    _reindex();
  }

  void _reindex() {
    _order
      ..clear()
      ..addAll({
        for (var i = 0; i < _selected.length; i++) _selected[i].id: i + 1,
      });
  }
}
