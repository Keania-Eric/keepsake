import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import 'book_assembly.dart';
import 'book_page.dart';

/// Plays BookAssembly on a loop: three prints drop into the spread one
/// after another, then the leaf turns (0.9 s) onto a fresh spread.
/// The book is illustrative; the counter beside it tracks real progress.
class BookAssemblyLoop extends StatefulWidget {
  const BookAssemblyLoop({
    super.key,
    required this.photos,
    required this.captionFor,
    required this.fill,
  });

  /// Photo assets, placed in order and wrapping around.
  final List<String> photos;

  /// Chapter caption for the photo at an index.
  final String Function(int index) captionFor;

  /// Share of the book built (thickens the page stack).
  final double fill;

  @override
  State<BookAssemblyLoop> createState() => _BookAssemblyLoopState();
}

class _BookAssemblyLoopState extends State<BookAssemblyLoop>
    with SingleTickerProviderStateMixin {
  static const _slots = 3;
  static final _cycle = AppMotion.printDrop * _slots + AppMotion.leafTurn;

  late final _clock = AnimationController(vsync: this, duration: _cycle);
  int _spread = 0;
  double _last = 0;

  @override
  void initState() {
    super.initState();
    _clock.addListener(() {
      // A wrap-around means a new spread has started.
      if (_clock.value < _last) _spread++;
      _last = _clock.value;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock
        ..stop()
        ..value = _dropShare * _slots;
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  static double get _dropShare =>
      AppMotion.printDrop.inMicroseconds / _cycle.inMicroseconds;

  String _photo(int i) => widget.photos[i % widget.photos.length];

  BookPose _pose(double v) {
    final base = _spread * _slots;
    BookSlot slot(int j) {
      final drop = ((v - j * _dropShare) / _dropShare).clamp(0.0, 1.0);
      return drop == 0 ? emptySlot : (photo: _photo(base + j), drop: drop);
    }

    final turning = v >= _dropShare * _slots;
    final turn = turning
        ? (v - _dropShare * _slots) / (1 - _dropShare * _slots)
        : null;
    final filledRight = [
      (photo: _photo(base + 1), drop: 1.0),
      (photo: _photo(base + 2), drop: 1.0),
    ];
    return BookPose(
      left: slot(0),
      caption: widget.captionFor(base % widget.photos.length),
      right: turning ? const [emptySlot, emptySlot] : [slot(1), slot(2)],
      turn: turn,
      leafFront: filledRight,
      fill: widget.fill,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _clock,
      builder: (context, _) => BookAssembly(pose: _pose(_clock.value)),
    );
  }
}
