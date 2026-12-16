import 'dart:ui';

import 'package:flutter/painting.dart' show HSLColor;

import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/design/contrast.dart';

void main() {
  const white = Color(0xFFFFFFFF);
  const black = Color(0xFF000000);

  test('black on white is 21:1 and a colour on itself is 1:1', () {
    expect(contrastRatio(black, white), closeTo(21, 0.001));
    expect(contrastRatio(white, black), closeTo(21, 0.001));
    expect(contrastRatio(white, white), closeTo(1, 0.001));
  });

  test('matches the WCAG reference for a known pair', () {
    // #767676 on white is the classic "just passes AA" grey: 4.54:1.
    expect(contrastRatio(const Color(0xFF767676), white), closeTo(4.54, 0.01));
  });

  test('the best foreground always reads at 4.5:1 or more', () {
    for (var r = 0; r < 256; r += 15) {
      for (var g = 0; g < 256; g += 15) {
        for (var b = 0; b < 256; b += 15) {
          final background = Color.fromARGB(255, r, g, b);
          final text = bestForeground(background);
          expect(
            contrastRatio(text, background),
            greaterThanOrEqualTo(4.5),
            reason: 'background $r,$g,$b',
          );
        }
      }
    }
  });

  group('ensureContrast', () {
    test('leaves a colour that already passes alone', () {
      const colour = Color(0xFF1D4ED8);
      expect(ensureContrast(colour, white, 3), colour);
    });

    test('lightens on a dark page and darkens on a light one', () {
      const yellow = Color(0xFFFFEB3B);
      final onLight = ensureContrast(yellow, white, 3);
      expect(contrastRatio(onLight, white), greaterThanOrEqualTo(3));
      expect(relativeLuminance(onLight), lessThan(relativeLuminance(yellow)));

      const navy = Color(0xFF0A1F5C);
      final onDark = ensureContrast(navy, black, 3);
      expect(contrastRatio(onDark, black), greaterThanOrEqualTo(3));
      expect(relativeLuminance(onDark), greaterThan(relativeLuminance(navy)));
    });

    test('keeps the hue while it moves the lightness', () {
      const orange = Color(0xFFFFA000);
      final moved = ensureContrast(orange, white, 4.5);
      final before = HSLColor.fromColor(orange).hue;
      final after = HSLColor.fromColor(moved).hue;
      expect((before - after).abs(), lessThan(8));
    });

    test('reaches the ratio for every hue on both pages', () {
      for (var hue = 0; hue < 360; hue += 10) {
        for (final page in [white, black, const Color(0xFF09090B)]) {
          final colour = HSLColor.fromAHSL(1, hue.toDouble(), 0.9, 0.5);
          final result = ensureContrast(colour.toColor(), page, 3);
          expect(
            contrastRatio(result, page),
            greaterThanOrEqualTo(3),
            reason: 'hue $hue on ${page.toARGB32().toRadixString(16)}',
          );
        }
      }
    });
  });
}
