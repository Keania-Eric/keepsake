---
name: visual-validate
description: Use to check an implemented Flutter screen or component against its Figma reference (golden render vs cached Figma PNG), and before marking any screen done.
---

# Visual validation

## 1. Render a golden at the Figma frame size
Put the golden test in `mobile/test/golden/<feature>/<screen>_golden_test.dart`, using the shared `pumpGolden` helper (`test/helpers/golden.dart`). That helper sets the surface size to the Figma frame (e.g. 375×812), `devicePixelRatio: 1` and the app theme, and it loads the bundled fonts through `test/flutter_test_config.dart`. Render one golden per state.
```bash
cd mobile && flutter test --update-goldens test/golden/<feature>
```

## 2. Compare
```bash
python3 mobile/tool/visual_diff.py mobile/design/screens/<screen>.png mobile/test/golden/<feature>/goldens/<screen>.png -o /tmp/claude-diff/<screen>.png
```
This prints the mismatch % and the bounding boxes of the regions that differ, and writes a side-by-side image: **Figma | Flutter | diff heat-map**. Read that one composite image rather than the separate images, which keeps tokens down.

## 3. Judge and fix
- Sub-pixel anti-aliasing and font rasterisation will always differ a little. Don't chase them. Look for: wrong spacing or alignment, sizes, font weight and size, colour, radius, shadow, icon, a missing element, or clipping.
- Fix in this order: layout and spacing, then typography, then colour and effects.
- Repeat until the remaining differences are rendering noise only. If a difference is deliberate (for example a platform convention), log it in `DECISIONS.md`.
- To get an independent pass on a whole screen or feature, run the `ui-reviewer` agent.

## 4. Responsiveness sweep (no Figma needed)
Pump the screen at 320×568 and 430×932, and at `textScaler: TextScaler.linear(1.3)`. The test must report no overflow errors.

## Live preview (optional)
Goldens can't show animations or interactions. For those, run on an Android emulator (`flutter run`) once the Android SDK is installed. The project has no `web/` platform, so the web-server preview isn't available unless it is added deliberately.
