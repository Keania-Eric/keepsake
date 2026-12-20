import 'package:keepsake/features/tour/tour_controller.dart';

/// A running tour, fast-forwarded to the start of [stage].
TourController tourAt(TourStage stage) {
  final tour = TourController()..start();
  for (final s in TourStage.values.takeWhile((s) => s != stage)) {
    for (final step in TourController.steps[s] ?? const <TourStep>[]) {
      tour.reached(step.target);
    }
  }
  return tour;
}
