import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/design/typography.dart';

/// Tests use a placeholder font unless one is loaded, so load the real files.
Future<void> loadFonts() async {
  const files = {
    AppFonts.ui: 'assets/fonts/Inter-Variable.ttf',
    AppFonts.banglaUi: 'assets/fonts/NotoSansBengali-Variable.ttf',
    AppFonts.banglaReading: 'assets/fonts/NotoSerifBengali-Variable.ttf',
  };
  for (final entry in files.entries) {
    final bytes = File(entry.value).readAsBytesSync();
    final loader = FontLoader(entry.key)
      ..addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
  }
}

double widthOf(String text, String family) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(fontFamily: family, fontSize: 40),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  return painter.width;
}

void main() {
  setUpAll(loadFonts);

  group('the fonts are bundled and used', () {
    test('every text style falls back to the bundled Bangla font', () {
      final theme = appTextTheme();
      for (final style in [
        theme.h1Large,
        theme.h1,
        theme.h2,
        theme.h3,
        theme.h4,
        theme.p,
        theme.blockquote,
        theme.table,
        theme.list,
        theme.lead,
        theme.large,
        theme.small,
        theme.muted,
      ]) {
        expect(style.fontFamilyFallback, contains(AppFonts.banglaUi));
      }
    });

    test('the font files are present and carry their licences', () {
      for (final name in [
        'Inter-Variable.ttf',
        'NotoSansBengali-Variable.ttf',
        'NotoSerifBengali-Variable.ttf',
        'OFL-Inter.txt',
        'OFL-NotoSansBengali.txt',
        'OFL-NotoSerifBengali.txt',
      ]) {
        expect(File('assets/fonts/$name').existsSync(), isTrue, reason: name);
      }
      expect(
        File('assets/fonts/OFL-Inter.txt').readAsStringSync(),
        contains('SIL Open Font License'),
      );
    });
  });

  group('Bangla is shaped, not just drawn letter by letter', () {
    // A conjunct (juktakkhor) joins consonants with a virama into one glyph
    // that is narrower than the consonants written apart. If shaping were
    // missing, the width would be the sum of the parts.
    const conjuncts = {
      'ক্ষ': ['ক', '্', 'ষ'],
      'জ্ঞ': ['জ', '্', 'ঞ'],
      'ত্র': ['ত', '্', 'র'],
    };

    for (final family in [AppFonts.banglaUi, AppFonts.banglaReading]) {
      for (final entry in conjuncts.entries) {
        test('${entry.key} is one glyph in $family', () {
          final joined = widthOf(entry.key, family);
          final apart = entry.value
              .map((part) => widthOf(part, family))
              .reduce((a, b) => a + b);
          expect(joined, greaterThan(0));
          expect(joined, lessThan(apart), reason: 'not shaped');
        });
      }
    }

    test('Latin and Bangla mix in one line', () {
      final mixed = widthOf('Chapter ১: শুরু', AppFonts.ui);
      expect(mixed, greaterThan(widthOf('Chapter ', AppFonts.ui)));
    });
  });

  testWidgets('a sample page renders (set BANGLA_SHOT to a path to keep it)', (
    tester,
  ) async {
    final key = GlobalKey();
    const bangla = 'যুক্তাক্ষর: ক্ষ জ্ঞ ত্র শ্রী ঙ্গ — বাংলা উপন্যাস লেখক';
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          key: key,
          child: Container(
            color: const Color(0xFFFFFFFF),
            padding: const EdgeInsets.all(24),
            width: 900,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Novelist: Chapter ১ — শুরু',
                  style: TextStyle(
                    fontFamily: AppFonts.ui,
                    fontFamilyFallback: fontFallback,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111111),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  bangla,
                  style: TextStyle(
                    fontFamily: AppFonts.banglaUi,
                    fontSize: 24,
                    color: Color(0xFF111111),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'সে ধীরে ধীরে দরজাটা খুলল। বাইরে তখনও বৃষ্টি পড়ছিল, আর ঘাটের '
                  'ঘণ্টাটা কোথাও বাজছিল। Mara looked back once, then went on.',
                  style: proseStyle(color: const Color(0xFF111111)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final path = Platform.environment['BANGLA_SHOT'];
    if (path != null) {
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        File(path).writeAsBytesSync(data!.buffer.asUint8List());
      });
    }
    expect(find.byType(Text), findsNWidgets(3));
  });
}
