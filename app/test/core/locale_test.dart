import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/core/locale.dart';
import 'package:novelist_app/l10n/l10n.dart';

import '../support/app_harness.dart';

void main() {
  final supported = AppLocalizations.supportedLocales;

  group('which language the app opens in', () {
    test('a device in English or Bangla gets that language', () {
      expect(
        resolveLocale([const Locale('en', 'GB')], supported).languageCode,
        'en',
      );
      expect(
        resolveLocale([const Locale('bn', 'BD')], supported).languageCode,
        'bn',
      );
    });

    test('the first of the device\'s languages that the app has wins', () {
      expect(
        resolveLocale([
          const Locale('fr'),
          const Locale('bn'),
        ], supported).languageCode,
        'bn',
      );
      expect(
        resolveLocale([
          const Locale('bn'),
          const Locale('en'),
        ], supported).languageCode,
        'bn',
      );
    });

    test('a language the app does not have gets English, not the first one in the list', () {
      expect(
        supported.first.languageCode,
        'bn',
        reason: 'the trap: Bangla sorts first',
      );
      expect(resolveLocale([const Locale('fr')], supported).languageCode, 'en');
      expect(
        resolveLocale([
          const Locale('hi', 'IN'),
          const Locale('de'),
        ], supported).languageCode,
        'en',
      );
    });

    test('a device with no language set gets English', () {
      expect(resolveLocale(const [], supported).languageCode, 'en');
      expect(resolveLocale(null, supported).languageCode, 'en');
    });
  });

  testWidgets('an app on a French device opens in English', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('fr', 'FR')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await pumpApp(tester);
    expect(find.text('Connect to a server'), findsOneWidget);
  });

  testWidgets('an app on a Bangla device opens in Bangla', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('bn', 'BD')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await pumpApp(tester);
    expect(find.text('Connect to a server'), findsNothing);
    expect(find.text('একটি সার্ভারে সংযুক্ত হন'), findsOneWidget);
  });
}
