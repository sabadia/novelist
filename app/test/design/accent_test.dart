import 'dart:ui';

import 'package:flutter/painting.dart' show HSLColor;

import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/design/accent.dart';
import 'package:novelist_app/design/contrast.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  group('saving and reading a choice', () {
    test('every kind survives a round trip', () {
      final choices = [
        AccentChoice.system,
        AccentChoice.monochrome,
        AccentChoice.preset('violet'),
        AccentChoice.custom(const Color(0xFFFF3366)),
      ];
      for (final choice in choices) {
        expect(AccentChoice.decode(choice.encode()), choice);
      }
      expect(
        AccentChoice.custom(const Color(0xFFFF3366)).encode(),
        'custom:FF3366',
      );
    });

    test('damaged or unknown values read as the system accent', () {
      for (final bad in [
        null,
        '',
        'rainbow',
        'preset:',
        'preset:magenta',
        'custom:',
        'custom:XYZ123',
        'custom:FF33',
        'custom:FF336699',
        'CUSTOM:FF3366',
      ]) {
        expect(AccentChoice.decode(bad), AccentChoice.system, reason: '$bad');
      }
    });

    test('a preset must be one the design ships', () {
      expect(() => AccentChoice.preset('magenta'), throwsArgumentError);
      for (final name in presetNames) {
        expect(AccentChoice.preset(name).preset, name);
      }
    });

    test('hex input is forgiving about # and case but not about length', () {
      expect(parseHex('#ff3366'), const Color(0xFFFF3366));
      expect(parseHex(' FF3366 '), const Color(0xFFFF3366));
      expect(parseHex('F36'), isNull);
      expect(parseHex('GG3366'), isNull);
      expect(parseHex(''), isNull);
    });

    test('a custom colour ignores transparency', () {
      final choice = AccentChoice.custom(const Color(0x33FF3366));
      expect(choice.custom!.a, 1);
    });
  });

  group('the colour scheme', () {
    test('monochrome is zinc, and system without a system accent is too', () {
      for (final b in Brightness.values) {
        final zinc = ShadColorScheme.fromName('zinc', brightness: b);
        expect(schemeFor(b, AccentChoice.monochrome).primary, zinc.primary);
        expect(schemeFor(b, AccentChoice.system).primary, zinc.primary);
      }
    });

    test('a preset is the shadcn scheme of that name', () {
      final blue = ShadColorScheme.fromName(
        'blue',
        brightness: Brightness.dark,
      );
      expect(
        schemeFor(Brightness.dark, AccentChoice.preset('blue')).primary,
        blue.primary,
      );
    });

    test('the system accent colours the primary when there is one', () {
      const accent = Color(0xFF2E7D32);
      final scheme = schemeFor(
        Brightness.light,
        AccentChoice.system,
        systemAccent: accent,
      );
      expect(scheme.primary, isNot(ShadColorScheme.fromName('zinc').primary));
      expect(scheme.ring, scheme.primary);
    });

    test('any colour gives readable buttons and a visible focus ring', () {
      // A sweep over hue, saturation and lightness, on both pages.
      for (final brightness in Brightness.values) {
        for (var h = 0; h < 360; h += 15) {
          for (final s in [0.0, 0.5, 1.0]) {
            for (final l in [0.05, 0.25, 0.5, 0.75, 0.95]) {
              final seed = HSLColor.fromAHSL(1, h.toDouble(), s, l).toColor();
              final scheme = accentScheme(brightness, seed);
              final label = 'h$h s$s l$l $brightness';
              expect(
                contrastRatio(scheme.primaryForeground, scheme.primary),
                greaterThanOrEqualTo(minTextContrast),
                reason: 'text on button, $label',
              );
              expect(
                contrastRatio(scheme.primary, scheme.background),
                greaterThanOrEqualTo(minUiContrast),
                reason: 'button against page, $label',
              );
              expect(scheme.ring, scheme.primary);
            }
          }
        }
      }
    });

    test('a red accent does not touch the error colours', () {
      for (final b in Brightness.values) {
        final zinc = ShadColorScheme.fromName('zinc', brightness: b);
        final scheme = accentScheme(b, const Color(0xFFFF0000));
        expect(scheme.destructive, zinc.destructive);
        expect(scheme.border, zinc.border);
        expect(scheme.background, zinc.background);
        expect(scheme.mutedForeground, zinc.mutedForeground);
      }
    });

    test('the chosen colour is kept when it is already readable', () {
      const seed = Color(0xFF1D4ED8);
      final scheme = accentScheme(Brightness.light, seed);
      expect(scheme.primary, seed);
    });
  });

  group('text and error colours read at 4.5:1 in every scheme', () {
    final choices = [
      AccentChoice.monochrome,
      AccentChoice.system,
      for (final name in presetNames) AccentChoice.preset(name),
      AccentChoice.custom(const Color(0xFFFF0000)),
    ];
    for (final b in Brightness.values) {
      for (final choice in choices) {
        test('${b.name} ${choice.kind.name} ${choice.preset ?? ''}', () {
          final s = schemeFor(b, choice, systemAccent: const Color(0xFFE91E63));
          expect(
            contrastRatio(s.destructive, s.background),
            greaterThanOrEqualTo(4.5),
          );
          expect(
            contrastRatio(s.destructiveForeground, s.destructive),
            greaterThanOrEqualTo(4.5),
          );
          for (final ground in [s.background, s.card]) {
            expect(
              contrastRatio(s.foreground, ground),
              greaterThanOrEqualTo(4.5),
            );
            expect(
              contrastRatio(s.mutedForeground, ground),
              greaterThanOrEqualTo(4.5),
              reason:
                  'secondary text on ${ground.toARGB32().toRadixString(16)}',
            );
          }
        });
      }
    }
  });
}
