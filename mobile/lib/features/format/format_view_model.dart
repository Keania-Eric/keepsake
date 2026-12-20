import '../../core/utils/view_state.dart';
import '../../data/models/book.dart';
import '../../data/models/cover_design.dart';
import '../shared/draft_view_model.dart';

/// Drives 08: format, shade, type and the cover text, all live on the
/// render; Continue saves them.
class FormatViewModel extends DraftViewModel {
  FormatViewModel({required super.books});

  static const maxTitle = 30;
  static const maxSubtitle = 40;
  static const maxSpine = 32;

  /// Naira prices from Figma 08.
  static const prices = {
    BookFormat.softcover: 28500,
    BookFormat.hardcover: 45000,
  };

  Book? get book => switch (state) {
    Ready(:final data) => data,
    _ => null,
  };

  @override
  void onLoaded(Book draft) {}

  /// Spine prefill when none is set: title · year [ASSUMPTION].
  static String suggestedSpine(Book b) {
    final year = RegExp(r'\d{4}').firstMatch(b.subtitle ?? '')?.group(0);
    return year == null ? b.title : '${b.title} · $year';
  }

  void _edit(Book Function(Book b) f) {
    final b = book;
    if (b != null) replaceDraft(f(b));
  }

  void setFormat(BookFormat f) => _edit((b) => b.copyWith(format: f));
  void setShade(CoverShade s) =>
      _edit((b) => b.copyWith(cover: b.cover.copyWith(shade: s)));
  void setType(CoverType t) =>
      _edit((b) => b.copyWith(cover: b.cover.copyWith(type: t)));
  void setTitle(String v) => _edit((b) => b.copyWith(title: v));
  void setSubtitle(String v) => _edit((b) => b.copyWith(subtitle: v));
  void setSpine(String v) => _edit((b) => b.copyWith(spineText: v));

  bool get canContinue => (book?.title.trim().isNotEmpty ?? false) && !saving;

  /// Saves the edits (and the spine prefill); true once stored.
  Future<bool> save() async {
    final b = book;
    if (b == null || !canContinue) return false;
    return saveDraft(
      b.copyWith(
        title: b.title.trim(),
        spineText: (b.spineText ?? suggestedSpine(b)).trim(),
      ),
    );
  }
}
