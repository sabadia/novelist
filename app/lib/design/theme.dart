import 'dart:ui' show Brightness, Color;

import 'package:novelist_app/design/accent.dart';
import 'package:novelist_app/design/theme_settings.dart';
import 'package:novelist_app/design/typography.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The app's themes, built from what the person chose and what the system says.
abstract final class AppTheme {
  static ShadThemeData build(
    Brightness brightness,
    ThemeSettings settings, {
    Color? systemAccent,
  }) {
    return ShadThemeData(
      brightness: brightness,
      textTheme: appTextTheme(),
      colorScheme: schemeFor(
        brightness,
        settings.accent,
        systemAccent: systemAccent,
      ),
    );
  }
}
