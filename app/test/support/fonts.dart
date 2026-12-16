import 'dart:io';

import 'package:flutter/services.dart';

/// The app's own fonts, so text takes the room it really takes. The test font
/// draws every character as a square.
Future<void> loadAppFonts() async {
  const files = {
    'Inter': 'assets/fonts/Inter-Variable.ttf',
    'NotoSansBengali': 'assets/fonts/NotoSansBengali-Variable.ttf',
    'NotoSerifBengali': 'assets/fonts/NotoSerifBengali-Variable.ttf',
  };
  for (final MapEntry(key: family, value: path) in files.entries) {
    final bytes = File(path).readAsBytesSync();
    await (FontLoader(
      family,
    )..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
  }
}
