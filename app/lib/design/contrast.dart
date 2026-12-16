import 'dart:math' as math;
import 'dart:ui' show Color;

import 'package:flutter/painting.dart' show HSLColor;

/// WCAG 2.x relative luminance of [color], from 0 (black) to 1 (white).
double relativeLuminance(Color color) {
  double linear(double c) =>
      c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * linear(color.r) +
      0.7152 * linear(color.g) +
      0.0722 * linear(color.b);
}

/// The WCAG contrast ratio between two colours, from 1 (identical) to 21.
double contrastRatio(Color a, Color b) {
  final la = relativeLuminance(a);
  final lb = relativeLuminance(b);
  final lighter = math.max(la, lb);
  final darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

/// Black or white, whichever reads better on [background]. Always at least
/// 4.5:1, because the worst case (a mid-tone background) is about 4.58:1.
Color bestForeground(
  Color background, {
  Color light = const Color(0xFFFFFFFF),
  Color dark = const Color(0xFF000000),
}) {
  return contrastRatio(light, background) >= contrastRatio(dark, background)
      ? light
      : dark;
}

/// Moves [color] towards white or black, in the direction that separates it
/// from [against], until the contrast between them is at least [minRatio].
/// The hue and saturation are kept as far as possible. When no lightness
/// reaches the ratio, the extreme (black or white) is returned.
Color ensureContrast(Color color, Color against, double minRatio) {
  if (contrastRatio(color, against) >= minRatio) return color;
  final hsl = HSLColor.fromColor(color);
  final towardsWhite = relativeLuminance(against) < 0.5;
  for (var step = 1; step <= 100; step++) {
    final lightness = (hsl.lightness + (towardsWhite ? step : -step) / 100)
        .clamp(0.0, 1.0);
    final candidate = hsl.withLightness(lightness).toColor();
    if (contrastRatio(candidate, against) >= minRatio) return candidate;
  }
  return towardsWhite ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
}
