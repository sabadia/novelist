import 'package:flutter/painting.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The bundled font families.
abstract final class AppFonts {
  /// Latin text in the interface.
  static const ui = 'Inter';

  /// Bangla text in the interface, and the fallback for any Bangla glyph.
  static const banglaUi = 'NotoSansBengali';

  /// Bangla and Latin prose in the reader, where a serif reads better.
  static const banglaReading = 'NotoSerifBengali';
}

/// Families tried, in order, for a character the main font does not have.
///
/// Without an explicit list a web build asks a Google server for a font that
/// has the glyph, which breaks offline and self-hosted use and tells a third
/// party what is being written.
const fontFallback = <String>[AppFonts.banglaUi];

/// shadcn's text theme in Inter, with Bangla falling back to Noto Sans Bengali
/// in every style, so mixed English and Bangla text looks the same everywhere.
ShadTextTheme appTextTheme() {
  final base = ShadTextTheme(family: AppFonts.ui);
  TextStyle withFallback(TextStyle style) =>
      style.copyWith(fontFamilyFallback: fontFallback);
  return ShadTextTheme(
    family: AppFonts.ui,
    h1Large: withFallback(base.h1Large),
    h1: withFallback(base.h1),
    h2: withFallback(base.h2),
    h3: withFallback(base.h3),
    h4: withFallback(base.h4),
    p: withFallback(base.p),
    blockquote: withFallback(base.blockquote),
    table: withFallback(base.table),
    list: withFallback(base.list),
    lead: withFallback(base.lead),
    large: withFallback(base.large),
    small: withFallback(base.small),
    muted: withFallback(base.muted),
  );
}

/// The style for a scene's prose: a serif for reading, with Bangla in Noto
/// Serif Bengali, at the size, line height and weight the reader chose.
TextStyle proseStyle({
  double fontSize = 18,
  double lineHeight = 1.7,
  Color? color,
}) {
  return TextStyle(
    fontFamily: AppFonts.banglaReading,
    fontFamilyFallback: const [AppFonts.ui, AppFonts.banglaUi],
    fontSize: fontSize,
    height: lineHeight,
    color: color,
  );
}
