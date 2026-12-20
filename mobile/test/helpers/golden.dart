import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/core/theme/app_spacing.dart';
import 'package:keepsake/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Figma frame size (every Keepsake screen is 390×844).
const figmaFrame = Size(390, 844);

/// Sizes used for the overflow sweep (smallest and largest common phones).
const sweepSizes = [Size(320, 568), Size(430, 932)];

/// Pumps [child] inside the app theme at [size] logical px and DPR 1, so a
/// golden is pixel-comparable with a 1x Figma export.
Future<void> pumpGolden(
  WidgetTester tester,
  Widget child, {
  Size size = figmaFrame,
  double textScale = 1,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // flutter_test draws BoxShadows unblurred by default; goldens need the
  // real, soft shadows to compare with Figma.
  debugDisableShadows = false;
  addTearDown(() => debugDisableShadows = true);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: child,
      ),
    ),
  );
  await tester.pumpAndSettle();
  await precacheImages(tester);
}

/// Fails if [child] overflows at any sweep size or at 1.3x text scale.
Future<void> expectNoOverflow(WidgetTester tester, Widget child) async {
  for (final size in [figmaFrame, ...sweepSizes]) {
    for (final scale in [1.0, 1.3]) {
      await pumpGolden(tester, child, size: size, textScale: scale);
      expect(
        tester.takeException(),
        isNull,
        reason: 'overflow/layout error at $size, text scale $scale',
      );
    }
  }
}

/// Pumps a component on the paper background at [width] (Figma frame width),
/// inset by the 24 pt screen margin, for component goldens and tests.
Future<void> pumpComponent(
  WidgetTester tester,
  Widget child, {
  double width = 390,
  double height = 200,
  double textScale = 1,
}) {
  return pumpGolden(
    tester,
    Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        child: Align(alignment: Alignment.topCenter, child: child),
      ),
    ),
    size: Size(width, height),
    textScale: textScale,
  );
}

/// Fails if [child] overflows at 320 pt wide or 1.3x text scale.
Future<void> expectComponentFits(
  WidgetTester tester,
  Widget child, {
  double height = 200,
}) async {
  for (final width in [320.0, 390.0, 430.0]) {
    for (final scale in [1.0, 1.3]) {
      await pumpComponent(
        tester,
        child,
        width: width,
        height: height,
        textScale: scale,
      );
      expect(
        tester.takeException(),
        isNull,
        reason: 'overflow at width $width, text scale $scale',
      );
    }
  }
}

/// Each golden matches a crop in `design/components/<name>.png`: the component
/// at its Figma size, 8 pt inset, on the surface it sits on in the screen.
const _pad = 8.0;

Future<void> componentGolden(
  WidgetTester tester,
  String name,
  Widget child, {
  required Size size,
  Color background = const Color(0x00000000),
  double left = _pad,
}) async {
  await pumpGolden(
    tester,
    // Material supplies the default text style that screens get from Scaffold.
    Material(
      color: background,
      child: Stack(
        children: [
          Positioned(
            left: left,
            top: _pad,
            width: size.width,
            height: size.height,
            child: Align(alignment: Alignment.topLeft, child: child),
          ),
        ],
      ),
    ),
    size: Size(size.width + 2 * left, size.height + 2 * _pad),
  );
  await expectLater(
    find.byType(Stack).first,
    matchesGoldenFile('goldens/$name.png'),
  );
}

/// Decodes every image in the tree so goldens show them. Asset images
/// resolve asynchronously, outside the fake-async zone `pump` advances.
Future<void> precacheImages(WidgetTester tester, {bool settle = true}) async {
  final providers = <ImageProvider>{};
  for (final w in tester.allWidgets) {
    switch (w) {
      case Image(:final image):
        providers.add(image);
      case DecoratedBox(decoration: BoxDecoration(:final image?)):
        providers.add(image.image);
      case Container(decoration: BoxDecoration(:final image?)):
        providers.add(image.image);
      default:
    }
  }
  if (providers.isEmpty) return;
  final context = tester.element(find.byType(MaterialApp).first);
  await tester.runAsync(
    () => Future.wait([for (final p in providers) precacheImage(p, context)]),
  );
  settle ? await tester.pumpAndSettle() : await tester.pump();
}
