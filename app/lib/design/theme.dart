import 'dart:ui' show Brightness;

import 'package:shadcn_ui/shadcn_ui.dart';

/// The app's themes. The accent system (system colour, presets, custom colour) replaces the
/// fixed monochrome scheme used here once the design-system issue lands.
abstract final class AppTheme {
  static ShadThemeData light() => ShadThemeData(
    brightness: Brightness.light,
    colorScheme: const ShadZincColorScheme.light(),
  );

  static ShadThemeData dark() => ShadThemeData(
    brightness: Brightness.dark,
    colorScheme: const ShadZincColorScheme.dark(),
  );
}
