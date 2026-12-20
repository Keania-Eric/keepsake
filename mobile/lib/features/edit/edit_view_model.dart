import 'dart:async';
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

import '../../core/utils/view_state.dart';
import '../../data/models/book.dart';
import '../../data/models/photo.dart';
import '../../data/models/spread.dart';
import '../shared/draft_view_model.dart';

enum EditTab { layout, adjust, caption }

/// Which field the Caption tab edits on a Text page (09i "Editing").
enum CaptionTarget { heading, shortLine }

/// What's selected on the spread: a page, and on it a photo slot.
@immutable
class EditSelection {
  const EditSelection({required this.left, this.slot});

  final bool left;
  final int? slot;

  @override
  bool operator ==(Object other) =>
      other is EditSelection && other.left == left && other.slot == slot;

  @override
  int get hashCode => Object.hash(left, slot);
}

/// Drives 09: the spreads, the one on screen, what's selected on it, the
/// open tab, and every edit (layout, photo, caption).
class EditViewModel extends DraftViewModel {
  EditViewModel({
    required super.books,
    this.initialSpread = 0,
    this.initialTab = EditTab.layout,
  });

  final int initialSpread;
  final EditTab initialTab;

  static const maxCaption = 80;

  List<Spread> _spreads = const [];
  List<Spread> get spreads => _spreads;

  int _index = 0;
  int get index => _index;
  Spread? get spread => _spreads.isEmpty ? null : _spreads[_index];

  EditSelection _selection = const EditSelection(left: false, slot: 0);
  EditSelection get selection => _selection;

  late EditTab _tab = initialTab;
  EditTab get tab => _tab;

  CaptionTarget _target = CaptionTarget.shortLine;
  CaptionTarget get target => _target;

  Book? get book => switch (state) {
    Ready(:final data) => data,
    _ => null,
  };

  BookPage? get page => spread?.page(_selection.left);

  PlacedPhoto? get photo {
    final p = page;
    final s = _selection.slot;
    if (p == null || s == null || s >= p.slots.length) return null;
    return p.slots[s];
  }

  /// Page 1 (left of the opening spread) gets the Title tile.
  bool get onPageOne => _index == 0 && _selection.left;

  int get pageCount => _spreads.length * 2;

  @override
  Future<void> load() async {
    await super.load();
    final b = book;
    if (b == null) return;
    try {
      _spreads = await books.spreads(b);
      _index = initialSpread.clamp(0, _spreads.length - 1);
      _selectDefault();
    } on Object {
      _spreads = const [];
    }
    notifyListeners();
  }

  void _selectDefault() {
    final s = spread;
    if (s == null) return;
    final right = s.right.layout.slots > 0;
    final onLeft = !right || s.left.layout == PageLayout.grid;
    final p = s.page(onLeft);
    _selection = EditSelection(
      left: onLeft,
      slot: p.layout.slots > 0 ? 0 : null,
    );
  }

  void show(int i) {
    if (i == _index || i < 0 || i >= _spreads.length) return;
    _index = i;
    _selectDefault();
    if (_tab == EditTab.adjust && photo == null) _tab = EditTab.layout;
    notifyListeners();
  }

  void setTab(EditTab t) {
    if (t == EditTab.adjust && photo == null) return;
    _tab = t;
    notifyListeners();
  }

  void selectSlot(bool left, int slot) {
    _selection = EditSelection(left: left, slot: slot);
    notifyListeners();
  }

  void selectPage(bool left) {
    final p = spread?.page(left);
    if (p == null) return;
    final first = p.slots.indexWhere((s) => s != null);
    _selection = EditSelection(left: left, slot: first < 0 ? null : first);
    if (_tab == EditTab.adjust && photo == null) _tab = EditTab.layout;
    notifyListeners();
  }

  void _editPage(BookPage Function(BookPage p) f) {
    final s = spread;
    if (s == null) return;
    final next = [..._spreads];
    next[_index] = s.withPage(_selection.left, f(s.page(_selection.left)));
    _spreads = List.unmodifiable(next);
    notifyListeners();
    unawaited(_persist());
  }

  Future<void> _persist() async {
    final b = book;
    if (b != null) await books.saveSpreads(b, _spreads);
  }

  void setLayout(PageLayout l) {
    _editPage((p) => p.withLayout(l));
    final slots = page?.layout.slots ?? 0;
    final s = _selection.slot;
    _selection = EditSelection(
      left: _selection.left,
      slot: slots == 0 ? null : (s == null || s >= slots ? 0 : s),
    );
    notifyListeners();
  }

  void keepAnyway() => _editPage((p) => p.copyWith(softAccepted: true));

  void setCaption(String v) {
    final p = page;
    if (p?.layout == PageLayout.text && _target == CaptionTarget.heading) {
      _editPage((p) => p.copyWith(heading: v));
    } else {
      _editPage((p) => p.copyWith(caption: v));
    }
  }

  String get captionText {
    final p = page;
    if (p == null) return '';
    return p.layout == PageLayout.text && _target == CaptionTarget.heading
        ? p.heading
        : p.caption;
  }

  void setTarget(CaptionTarget f) {
    _target = f;
    notifyListeners();
  }

  void setPlace(CaptionPlace v) => _editPage((p) => p.copyWith(place: v));
  void setStyle(CaptionStyle v) => _editPage((p) => p.copyWith(style: v));

  void _editPhoto(PlacedPhoto Function(PlacedPhoto ph) f) {
    final s = _selection.slot;
    if (s == null || photo == null) return;
    _editPage((p) {
      final slots = [...p.slots];
      final current = slots[s];
      if (current != null) slots[s] = f(current);
      return p.copyWith(slots: slots);
    });
  }

  /// Zooming out pulls the pan back so the photo still fills its slot.
  void setZoom(double z) => _editPhoto((ph) {
    final zoom = z.clamp(PhotoAdjust.minZoom, PhotoAdjust.maxZoom);
    final limit = (zoom - 1) / 2;
    final o = ph.adjust.offset;
    return ph.copyWith(
      adjust: ph.adjust.copyWith(
        zoom: zoom,
        offset: Offset(o.dx.clamp(-limit, limit), o.dy.clamp(-limit, limit)),
      ),
    );
  });
  void rotate() => _editPhoto(
    (ph) => ph.copyWith(
      adjust: ph.adjust.copyWith(
        quarterTurns: (ph.adjust.quarterTurns + 1) % 4,
      ),
    ),
  );
  void toggleFit() => _editPhoto(
    (ph) => ph.copyWith(adjust: ph.adjust.copyWith(fit: !ph.adjust.fit)),
  );
  void flip() => _editPhoto(
    (ph) =>
        ph.copyWith(adjust: ph.adjust.copyWith(flipped: !ph.adjust.flipped)),
  );
  void resetAdjust() =>
      _editPhoto((ph) => ph.copyWith(adjust: const PhotoAdjust()));

  /// Pans by a fraction of the frame, kept inside what the zoom allows.
  void pan(double dx, double dy) => _editPhoto((ph) {
    final a = ph.adjust;
    final limit = (a.zoom - 1) / 2;
    return ph.copyWith(
      adjust: a.copyWith(
        offset: Offset(
          (a.offset.dx + dx).clamp(-limit, limit),
          (a.offset.dy + dy).clamp(-limit, limit),
        ),
      ),
    );
  });

  /// Puts [asset] into the selected slot (Swap row), or into [slot].
  void place(String asset, {int? slot}) {
    final s = slot ?? _selection.slot;
    if (s == null) return;
    _selection = EditSelection(left: _selection.left, slot: s);
    _editPage((p) {
      final slots = [...p.slots];
      if (s < slots.length) slots[s] = PlacedPhoto(asset);
      return p.copyWith(slots: slots);
    });
  }

  Set<String> get _onPages => {
    for (final s in _spreads)
      for (final p in [s.left, s.right])
        for (final ph in p.slots)
          if (ph != null) ph.asset,
  };

  /// The book's photos, unused ones first.
  List<String> get pickable {
    final used = _onPages;
    final all = <String>{
      for (final p in book?.photos ?? const <Photo>[]) p.asset,
    };
    return [
      ...all.where((a) => !used.contains(a)),
      ...all.where(used.contains),
    ];
  }

  int get unusedCount {
    final used = _onPages;
    return {for (final p in book?.photos ?? const <Photo>[]) p.asset}
        .where((a) => !used.contains(a))
        .length;
  }

  /// Already placed on the spread being edited (09e "On page").
  bool isOnPage(String asset) {
    final s = spread;
    if (s == null) return false;
    return [...s.left.slots, ...s.right.slots].any((p) => p?.asset == asset);
  }

  Future<bool> done() async {
    final b = book;
    if (b == null) return false;
    await books.saveSpreads(b, _spreads);
    return true;
  }
}
