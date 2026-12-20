import '../../core/utils/view_state.dart';
import '../../data/models/book.dart';
import '../../data/models/cover_design.dart';
import '../shared/draft_view_model.dart';

/// Copy for each template on 07. Linen, Bold shapes and Pressed bloom are
/// Figma placeholders ([ASSUMPTION] wording).
typedef TemplateCopy = ({String blurb, List<String> finish});

/// Drives 07: which template is in front, Photo wrap's mode, and saving the
/// choice to the draft.
class CoverViewModel extends DraftViewModel {
  CoverViewModel({required super.books, this.initial, this.initialMode});

  /// Template to open on instead of the draft's own (07b / 07c routes).
  final CoverTemplate? initial;
  final PhotoWrapMode? initialMode;

  static const copy = <CoverTemplate, TemplateCopy>{
    CoverTemplate.linen: (
      blurb: 'Woven linen cloth with the title stamped in foil. Classic, quiet, built to last.',
      finish: ['Linen cloth', 'Foil title', 'Texture'],
    ),
    CoverTemplate.petal: (
      blurb: 'Smooth soft-touch matte with a hand-drawn petal print. No texture, just silky.',
      finish: ['Smooth finish', 'Matte', 'Pattern'],
    ),
    CoverTemplate.boldShapes: (
      blurb: 'Bright cut-paper shapes on a smooth matte cover. Loud in the best way.',
      finish: ['Smooth finish', 'Matte', 'Pattern'],
    ),
    CoverTemplate.pressedBloom: (
      blurb: 'A single pressed wildflower on soft sage. Smooth matte, gently botanical.',
      finish: ['Smooth finish', 'Matte', 'Illustration'],
    ),
    CoverTemplate.photoWrap: (
      blurb: 'Your favourite shot on the cover. Choose how it sits.',
      finish: [],
    ),
  };

  CoverDesign _design = const CoverDesign();
  CoverDesign get design => _design;

  int get index => CoverTemplate.values.indexOf(_design.template);

  @override
  void onLoaded(Book draft) {
    _design = draft.cover.copyWith(template: initial, wrapMode: initialMode);
  }

  void show(int i) {
    final t = CoverTemplate.values[i];
    if (t == _design.template) return;
    _design = _design.copyWith(template: t);
    notifyListeners();
  }

  void setMode(PhotoWrapMode mode) {
    if (mode == _design.wrapMode) return;
    _design = _design.copyWith(wrapMode: mode);
    notifyListeners();
  }

  /// Saves the template; true once stored.
  Future<bool> use() async {
    final s = state;
    if (s is! Ready<Book>) return false;
    return saveDraft(s.data.copyWith(cover: _design));
  }
}
