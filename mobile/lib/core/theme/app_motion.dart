import 'package:material_ui/material_ui.dart';

/// Motion tokens from Design Guide › Foundations › Motion.
abstract final class AppMotion {
  /// Screen push: new screen slides 100% → 0, old one moves to −28%.
  static const screenPush = Duration(milliseconds: 420);
  static const screenPushCurve = Cubic(0.32, 0.72, 0, 1);
  static const screenPushParallax = 0.28;

  /// Press feedback on every tappable element.
  static const press = Duration(milliseconds: 80);
  static const pressScale = 0.97;

  /// Native-layer appear tweens.
  static const appear = Duration(milliseconds: 350);

  /// Bottom sheet.
  static const sheet = Duration(milliseconds: 300);
  static const sheetBackdrop = Duration(milliseconds: 250);
  static const sheetActionDelay = Duration(milliseconds: 280);

  /// Modal card (tour prompt, end card).
  static const modalBackdrop = Duration(milliseconds: 180);
  static const modalCard = Duration(milliseconds: 220);
  static const modalCardRise = 12.0;
  static const modalCurve = Cubic(0.2, 0.8, 0.2, 1);

  /// Score ring.
  static const scoreRingCurve = Cubic(0.22, 1, 0.36, 1);
  static const scoreRingPulse = Duration(milliseconds: 350);

  /// [ASSUMPTION] Count-up length is not specified.
  static const scoreRingCount = Duration(milliseconds: 800);

  /// Page drag.
  static const dragHold = Duration(milliseconds: 260);
  static const dragReflow = Duration(milliseconds: 240);
  static const countRoll = Duration(milliseconds: 220);

  /// Undo toast.
  static const toastIn = Duration(milliseconds: 180);
  static const toastRise = 8.0;
  static const toastVisible = Duration(milliseconds: 4500);

  /// Leaf turn (building, preview).
  static const leafTurn = Duration(milliseconds: 900);

  /// Tour spotlight.
  static const spotlightMove = Duration(milliseconds: 200);
  static const spotlightRingTurn = Duration(milliseconds: 2600);
  static const spotlightGlow = Duration(milliseconds: 2000);

  /// Book build: pages drop this far apart.
  static const bookBuildStagger = Duration(milliseconds: 80);

  /// Book build (04): one photo placed per step. Figma's frames put photo
  /// 31 of 34 at about 7 s.
  static const buildStep = Duration(milliseconds: 230);

  /// Pause on the finished book before moving on to /name [ASSUMPTION].
  static const buildHold = Duration(milliseconds: 700);

  /// A print dropping into its mount [ASSUMPTION: not specified].
  static const printDrop = Duration(milliseconds: 300);
  static const printDropScale = 1.08;
  static const printDropRise = 6.0;

  /// Chapter "placing" spinner turn and label pulse [ASSUMPTION].
  static const chapterSpin = Duration(milliseconds: 1000);
  static const placingPulse = Duration(milliseconds: 1200);

  /// Selection change inside a control (tabs, segmented, switch).
  /// [ASSUMPTION] Not specified; uses the appear tween's easing at 240 ms.
  static const control = Duration(milliseconds: 240);
  static const standardCurve = Curves.easeOutCubic;

  /// Photo wrap mode switch (07b ↔ 07c): crossfade, no slide (handoff).
  /// [ASSUMPTION] duration.
  static const coverCrossfade = Duration(milliseconds: 240);

  /// Picker selection badge: spring pop from 0.2, one overshoot [ASSUMPTION:
  /// Figma gives no duration].
  static const badgePop = Duration(milliseconds: 320);
  static const badgePopCurve = Curves.easeOutBack;
  static const badgePopFrom = 0.2;

  /// Flip-book leaf turn (11). **[ASSUMPTION]** not in the prototype.
  static const pageTurn = Duration(milliseconds: 420);
  static const pageTurnCurve = Curves.easeInOutCubic;

  /// TrackRide (15): the mini book's trip down the done line, looped.
  /// **[ASSUMPTION]** duration not in the prototype.
  static const trackRide = Duration(milliseconds: 2400);

  /// Tour glove bob (T1–T3). **[ASSUMPTION]** "Bobs gently", no timing.
  static const gloveBob = Duration(milliseconds: 1400);
  static const gloveBobRise = 6.0;
}
