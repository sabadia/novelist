import 'dart:ui' show Brightness, Color;

import 'package:novelist_app/design/contrast.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The colour schemes shadcn ships; the accent picker offers exactly these.
const presetNames = <String>[
  'blue',
  'gray',
  'green',
  'neutral',
  'orange',
  'red',
  'rose',
  'slate',
  'stone',
  'violet',
  'yellow',
  'zinc',
];

enum AccentKind {
  /// The operating system's accent colour; monochrome where there is none.
  system,

  /// The classic black and white.
  monochrome,

  /// One of [presetNames].
  preset,

  /// Any colour the person chose.
  custom,
}

/// What the person picked for the accent colour, and how it is saved.
///
/// Saved as `system`, `monochrome`, `preset:blue` or `custom:FF3366`. Anything
/// else (an older version, a hand-edited file) reads as [AccentChoice.system]
/// rather than failing.
class AccentChoice {
  const AccentChoice._(this.kind, {this.preset, this.custom});

  static const system = AccentChoice._(AccentKind.system);
  static const monochrome = AccentChoice._(AccentKind.monochrome);

  /// A shadcn preset by name. Throws [ArgumentError] for a name that is not one.
  factory AccentChoice.preset(String name) {
    if (!presetNames.contains(name)) {
      throw ArgumentError.value(name, 'name', 'not a preset');
    }
    return AccentChoice._(AccentKind.preset, preset: name);
  }

  /// A colour of the person's own (its transparency is ignored).
  factory AccentChoice.custom(Color color) =>
      AccentChoice._(AccentKind.custom, custom: color.withValues(alpha: 1));

  final AccentKind kind;
  final String? preset;
  final Color? custom;

  String encode() => switch (kind) {
    AccentKind.system => 'system',
    AccentKind.monochrome => 'monochrome',
    AccentKind.preset => 'preset:$preset',
    AccentKind.custom => 'custom:${hexOf(custom!)}',
  };

  static AccentChoice decode(String? saved) {
    if (saved == null) return system;
    if (saved == 'system') return system;
    if (saved == 'monochrome') return monochrome;
    if (saved.startsWith('preset:')) {
      final name = saved.substring(7);
      return presetNames.contains(name) ? AccentChoice.preset(name) : system;
    }
    if (saved.startsWith('custom:')) {
      final color = parseHex(saved.substring(7));
      return color == null ? system : AccentChoice.custom(color);
    }
    return system;
  }

  @override
  bool operator ==(Object other) =>
      other is AccentChoice &&
      other.kind == kind &&
      other.preset == preset &&
      other.custom == custom;

  @override
  int get hashCode => Object.hash(kind, preset, custom);

  @override
  String toString() => 'AccentChoice(${encode()})';
}

/// `RRGGBB` for [color], upper case, without a leading `#`.
String hexOf(Color color) {
  final rgb = color.toARGB32() & 0xFFFFFF;
  return rgb.toRadixString(16).padLeft(6, '0').toUpperCase();
}

/// A colour from `RRGGBB` or `#RRGGBB`, or null when the text is not one.
Color? parseHex(String text) {
  final hex = text.trim().replaceFirst('#', '');
  if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(hex)) return null;
  return Color(0xFF000000 | int.parse(hex, radix: 16));
}

/// The text colour on a button filled with the accent must read at 4.5:1, and
/// the accent itself (focus ring, selected state) must be seen at 3:1 against
/// the page. Both are guaranteed by [accentScheme] whatever colour is given.
const minTextContrast = 4.5;
const minUiContrast = 3.0;

/// The shadcn zinc scheme for [brightness] with [seed] as the primary colour.
///
/// Semantic colours (destructive, muted, borders) stay those of zinc, so a red
/// accent never looks like an error. The seed is moved towards white or black,
/// keeping its hue, only as far as needed to meet [minUiContrast] against the
/// page.
ShadColorScheme accentScheme(Brightness brightness, Color seed) {
  final base = brightness == Brightness.light
      ? const ShadZincColorScheme.light()
      : const ShadZincColorScheme.dark();
  final primary = ensureContrast(
    seed.withValues(alpha: 1),
    base.background,
    minUiContrast,
  );
  return base.copyWith(
    primary: primary,
    primaryForeground: bestForeground(primary),
    ring: primary,
    selection: primary.withValues(alpha: 0.3),
  );
}

/// The scheme for [choice]. [systemAccent] is the operating system's accent
/// colour, or null when the platform has none (then `system` is monochrome).
ShadColorScheme schemeFor(
  Brightness brightness,
  AccentChoice choice, {
  Color? systemAccent,
}) => readable(_rawSchemeFor(brightness, choice, systemAccent: systemAccent));

/// [scheme] with the colours that carry text held to the contrast WCAG asks
/// for. The stock shadcn red reads at 3.8:1 on white, below the 4.5:1 that
/// error text and the badge on a destructive fill need; this moves it only as
/// far as that takes and keeps the hue.
ShadColorScheme readable(ShadColorScheme scheme) {
  final destructive = ensureContrast(
    scheme.destructive,
    scheme.background,
    minTextContrast,
  );
  // Secondary text sits on the page and on cards and popovers.
  final muted = ensureContrast(
    ensureContrast(scheme.mutedForeground, scheme.background, minTextContrast),
    scheme.card,
    minTextContrast,
  );
  return scheme.copyWith(
    destructive: destructive,
    destructiveForeground: bestForeground(destructive),
    mutedForeground: muted,
  );
}

ShadColorScheme _rawSchemeFor(
  Brightness brightness,
  AccentChoice choice, {
  Color? systemAccent,
}) {
  return switch (choice.kind) {
    AccentKind.system =>
      systemAccent == null
          ? ShadColorScheme.fromName('zinc', brightness: brightness)
          : accentScheme(brightness, systemAccent),
    AccentKind.monochrome => ShadColorScheme.fromName(
      'zinc',
      brightness: brightness,
    ),
    AccentKind.preset => ShadColorScheme.fromName(
      choice.preset!,
      brightness: brightness,
    ),
    AccentKind.custom => accentScheme(brightness, choice.custom!),
  };
}
