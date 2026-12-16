import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:novelist_app/design/accent.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/app_harness.dart';

Future<void> boot(
  WidgetTester tester, {
  Map<String, Object> saved = const {},
  Color? systemAccent,
}) async {
  await pumpApp(
    tester,
    prefs: {for (final e in saved.entries) e.key: e.value},
    systemAccent: systemAccent,
  );
}

ShadColorScheme colours(WidgetTester tester) =>
    ShadTheme.of(tester.element(find.text('Novelist'))).colorScheme;

void main() {
  testWidgets('the app boots to the landing page', (tester) async {
    await boot(tester);
    expect(find.text('Novelist'), findsOneWidget);
  });

  testWidgets('it follows the system: light, then dark', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await boot(tester);
    expect(
      colours(tester).background,
      const ShadZincColorScheme.light().background,
    );

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(
      colours(tester).background,
      const ShadZincColorScheme.dark().background,
    );
  });

  testWidgets('a saved light or dark choice beats the system', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await boot(tester, saved: {'theme.mode': ThemeMode.light.name});
    expect(
      colours(tester).background,
      const ShadZincColorScheme.light().background,
    );
  });

  testWidgets('the system accent colours the app when the platform has one', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    const accent = Color(0xFF1D4ED8);
    await boot(tester, systemAccent: accent);
    expect(colours(tester).primary, accent);
  });

  testWidgets('without a system accent the default is the classic monochrome', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await boot(tester);
    expect(colours(tester).primary, const ShadZincColorScheme.light().primary);
  });

  testWidgets('a custom accent beats the system accent, and monochrome too', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await boot(
      tester,
      saved: {
        'theme.accent': AccentChoice.custom(const Color(0xFF7C3AED)).encode(),
      },
      systemAccent: const Color(0xFF1D4ED8),
    );
    expect(colours(tester).primary, const Color(0xFF7C3AED));
  });

  testWidgets('every text style in the live theme falls back to Bangla', (
    tester,
  ) async {
    await boot(tester);
    final text = ShadTheme.of(tester.element(find.text('Novelist'))).textTheme;
    for (final style in [text.h1, text.p, text.muted, text.small]) {
      expect(style.fontFamilyFallback, contains('NotoSansBengali'));
      expect(style.fontFamily, contains('Inter'));
    }
  });
}
