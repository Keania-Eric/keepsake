import 'package:flutter/foundation.dart';

/// Where the demo tour is (H): coach marks on Pick (T1), Edit (T2) and
/// Pages (T3), then the end card on Track (T4).
enum TourStage { pick, edit, pages, end }

/// One coach mark: the [target] it spotlights and what it says.
@immutable
class TourStep {
  const TourStep(this.target, this.message);

  /// A [TourTarget] id, e.g. 'edit.photo'.
  final String target;
  final String message;
}

/// Whether the demo tour is running (the prototype's `ks-tour` flag) and
/// which step is up. App-wide and in memory.
class TourController extends ChangeNotifier {
  /// Figma gives the first copy of each stage; the rest follow the
  /// handoff's step lists. **[ASSUMPTION]** wording after step 1.
  static const steps = <TourStage, List<TourStep>>{
    TourStage.pick: [
      TourStep('picker.photo', 'Tap photos to add or remove them'),
      TourStep('picker.add', 'Tap Add when you’re happy'),
    ],
    TourStage.edit: [
      TourStep('edit.photo', 'Tap a photo to edit it'),
      TourStep('edit.adjustDone', 'Zoom or flip it, then tap Done'),
      TourStep('edit.layouts', 'Try another layout'),
      TourStep('edit.tab.Caption', 'Open Caption to write a line'),
      TourStep('edit.tab.Layout', 'Head back to Layout'),
      TourStep('edit.pager', 'Swipe to the next spread'),
      TourStep('edit.done', 'Tap Done to see every page'),
    ],
    TourStage.pages: [
      TourStep('pages.spread', 'Hold a spread to move it'),
      TourStep('pages.bin', 'Drop it on the bin to remove it'),
      TourStep('pages.done', 'Tap Done to preview your book'),
    ],
  };

  bool? _enabled;
  TourStage _stage = TourStage.pick;
  int _index = 0;

  /// True once the user chose "Show me around", until it ends.
  bool get active => _enabled ?? false;

  /// The user has answered the prompt at least once.
  bool get answered => _enabled != null;

  TourStage get stage => _stage;

  /// 0-based step within [stage].
  int get index => _index;

  /// The coach mark to show on [on], or null.
  TourStep? stepOn(TourStage on) {
    if (!active || _stage != on) return null;
    final list = steps[on];
    return list == null || _index >= list.length ? null : list[_index];
  }

  int countOn(TourStage on) => steps[on]?.length ?? 0;

  void start() {
    _enabled = true;
    _stage = TourStage.pick;
    _index = 0;
    notifyListeners();
  }

  void decline() {
    _enabled = false;
    notifyListeners();
  }

  /// The user did what [target]'s step asked: move on. True if it did.
  bool reached(String target) {
    final step = stepOn(_stage);
    if (step == null || step.target != target) return false;
    final last = _index == countOn(_stage) - 1;
    if (last) {
      _stage = TourStage.values[_stage.index + 1];
      _index = 0;
    } else {
      _index++;
    }
    notifyListeners();
    return true;
  }

  /// Undo [target]'s step when its action was abandoned (a drag dropped
  /// short of the bin).
  void stepBack(String target) {
    if (stepOn(_stage)?.target != target || _index == 0) return;
    _index--;
    notifyListeners();
  }

  /// Skip tour, or the end card's buttons.
  void end() {
    _enabled = false;
    notifyListeners();
  }
}
