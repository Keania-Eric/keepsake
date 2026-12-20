import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

// Width of a sample string, so we can tell real glyphs from the test font.
double _width(TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: 'Keepsake bound in linen', style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

void main() {
  // The FlutterTest fallback font draws every glyph as a size×size box.
  const size = 20.0;
  const fallbackWidth = 23 * size;

  test('DM Sans is bundled and loaded', () {
    expect(
      _width(const TextStyle(fontFamily: 'DM Sans', fontSize: size)),
      isNot(fallbackWidth),
    );
  });

  test('DM Sans weight axis responds to FontVariation', () {
    double atWeight(double w) => _width(
      TextStyle(
        fontFamily: 'DM Sans',
        fontSize: size,
        fontVariations: [FontVariation.weight(w)],
      ),
    );
    expect(atWeight(600), greaterThan(atWeight(400)));
  });

  test('Instrument Serif regular and italic are bundled and loaded', () {
    const regular = TextStyle(fontFamily: 'Instrument Serif', fontSize: size);
    final italic = regular.copyWith(fontStyle: FontStyle.italic);
    expect(_width(regular), isNot(fallbackWidth));
    expect(_width(italic), isNot(_width(regular)));
  });

  test('book type fonts (Caveat, Liberation Serif) are bundled', () {
    for (final family in ['Caveat', 'Liberation Serif']) {
      expect(
        _width(TextStyle(fontFamily: family, fontSize: size)),
        isNot(fallbackWidth),
        reason: family,
      );
    }
  });
}
