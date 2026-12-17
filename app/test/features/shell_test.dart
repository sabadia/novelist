import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show AsyncData;
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/preferences.dart';
import 'package:novelist_app/design/accent.dart';
import 'package:novelist_app/design/theme_settings.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/shell/commands.dart';

import '../support/app_harness.dart';
import '../support/fake_server.dart';
import '../support/novel_fixtures.dart';

const signedIn = {
  'servers.profiles':
      '[{"id":"p1","name":"Home","url":"http://localhost:8000"}]',
  'servers.active': 'p1',
};

FakeServer server({String role = 'owner'}) =>
    novelServer(role: role, empty: true);

Future<ProviderContainerLike> open(
  WidgetTester tester, {
  Size size = const Size(1000, 800),
  String role = 'owner',
}) async {
  final container = await pumpApp(
    tester,
    server: server(role: role),
    prefs: signedIn,
    tokens: const {'p1': 'nvl_good'},
    size: size,
  );
  return container;
}

typedef ProviderContainerLike = dynamic;

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).first);
  await tester.tap(find.text(text).first);
  await tester.pumpAndSettle();
}

Future<void> openPalette(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pumpAndSettle();
}

void main() {
  group('the frame', () {
    testWidgets('a wide window has a sidebar with who is signed in', (
      tester,
    ) async {
      await open(tester);
      expect(find.text('Novels'), findsWidgets);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget, reason: 'the server');
      expect(find.text('Ada'), findsOneWidget);
      expect(find.text('Sign out'), findsOneWidget);
    });

    testWidgets('a narrow window moves navigation to the bottom', (
      tester,
    ) async {
      await open(tester, size: const Size(420, 800));
      expect(find.text('Novels'), findsWidgets);
      expect(find.text('Settings'), findsOneWidget);
      expect(
        find.text('Sign out'),
        findsNothing,
        reason: 'not on the small bar',
      );
    });

    testWidgets('navigating shows the page and keeps the frame', (
      tester,
    ) async {
      await open(tester);
      expect(
        find.text('You have no novels yet. Create one to begin.'),
        findsOneWidget,
      );
      await tapText(tester, 'Settings');
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Sign out'), findsOneWidget);
      await tapText(tester, 'Novels');
      expect(
        find.text('You have no novels yet. Create one to begin.'),
        findsOneWidget,
      );
    });

    testWidgets('signing out from the sidebar leaves for the connection page', (
      tester,
    ) async {
      await open(tester);
      await tapText(tester, 'Sign out');
      expect(find.text('Connect to a server'), findsOneWidget);
    });
  });

  testWidgets('says when the token could not be saved', (tester) async {
    final container = await open(tester);
    expect(find.textContaining('could not be saved'), findsNothing);
    final state = container.read(sessionProvider).value! as SignedIn;
    container.read(sessionProvider.notifier).state = AsyncData(
      SignedIn(
        profile: state.profile,
        identity: state.identity,
        token: state.token,
        notSaved: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('could not be saved'), findsOneWidget);
  });

  group('the command palette', () {
    testWidgets('Ctrl+K opens it and Escape closes it', (tester) async {
      await open(tester);
      await openPalette(tester);
      expect(find.text('Command palette'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Command palette'), findsNothing);
    });

    testWidgets('typing narrows the list and Enter runs the first match', (
      tester,
    ) async {
      final container = await open(tester);
      await openPalette(tester);
      await tester.enterText(find.byType(EditableText).first, 'dark');
      await tester.pump();
      expect(find.text('Use the dark theme'), findsOneWidget);
      expect(find.text('Use the light theme'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(container.read(themeSettingsProvider).mode, ThemeMode.dark);
      expect(find.text('Command palette'), findsNothing);
    });

    testWidgets('arrows move the choice and a click also runs a command', (
      tester,
    ) async {
      await open(tester);
      await openPalette(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(
        find.text('Appearance'),
        findsOneWidget,
        reason: 'the second command opens settings',
      );

      await openPalette(tester);
      await tester.tap(find.text('Go to novels'));
      await tester.pumpAndSettle();
      expect(
        find.text('You have no novels yet. Create one to begin.'),
        findsOneWidget,
      );
    });

    testWidgets('no match says so', (tester) async {
      await open(tester);
      await openPalette(tester);
      await tester.enterText(find.byType(EditableText).first, 'zzzzzz');
      await tester.pump();
      expect(find.text('No matching command.'), findsOneWidget);
    });

    test(
      'search needs every word, in any order, in the label or a keyword',
      () {
        final commands = [
          AppCommand(
            id: 'a',
            label: 'Use the dark theme',
            icon: const IconData(0),
            keywords: const ['night'],
            run: (c, r) {},
          ),
          AppCommand(
            id: 'b',
            label: 'Open settings',
            icon: const IconData(0),
            run: (c, r) {},
          ),
        ];
        List<String> ids(String q) => [
          for (final c in searchCommands(commands, q)) c.id,
        ];
        expect(ids(''), ['a', 'b']);
        expect(ids('DARK'), ['a']);
        expect(ids('theme dark'), ['a']);
        expect(ids('night'), ['a']);
        expect(ids('settings open'), ['b']);
        expect(ids('dark settings'), isEmpty);
        expect(ids('  '), ['a', 'b']);
      },
    );
  });

  group('settings', () {
    Future<dynamic> inSettings(WidgetTester tester) async {
      final container = await open(tester, size: const Size(1000, 1600));
      await tapText(tester, 'Settings');
      return container;
    }

    testWidgets('the theme is chosen and kept', (tester) async {
      final container = await inSettings(tester);
      await tapText(tester, 'Dark');
      expect(container.read(themeSettingsProvider).mode, ThemeMode.dark);
    });

    testWidgets('a preset accent is chosen from a swatch', (tester) async {
      final container = await inSettings(tester);
      await tester.tap(find.bySemanticsLabel('Violet'));
      await tester.pumpAndSettle();
      expect(
        container.read(themeSettingsProvider).accent,
        AccentChoice.preset('violet'),
      );
    });

    testWidgets('a custom colour is typed, and a bad one is explained', (
      tester,
    ) async {
      final container = await inSettings(tester);
      await tester.enterText(find.byType(EditableText).first, '7C3AED');
      await tester.pump();
      expect(
        container.read(themeSettingsProvider).accent,
        AccentChoice.custom(const Color(0xFF7C3AED)),
      );
      await tester.enterText(find.byType(EditableText).first, '7C3');
      await tester.pump();
      expect(find.text('Enter six hex digits, like 7C3AED.'), findsOneWidget);
      expect(
        container.read(themeSettingsProvider).accent,
        AccentChoice.custom(const Color(0xFF7C3AED)),
        reason: 'a bad entry changes nothing',
      );
    });

    testWidgets('a custom colour that was moved to stay readable says so', (
      tester,
    ) async {
      await inSettings(tester);
      await tester.enterText(find.byType(EditableText).first, 'FFEB3B');
      await tester.pump();
      expect(
        find.text('Adjusted slightly so text on it stays readable.'),
        findsOneWidget,
      );
    });

    testWidgets('the language switches at once and is saved', (tester) async {
      final container = await inSettings(tester);
      await tapText(tester, 'বাংলা');
      expect(find.text('চেহারা'), findsOneWidget);
      expect(
        container.read(sharedPreferencesProvider).getString('ui.locale'),
        'bangla',
      );
    });

    testWidgets('a server can be forgotten', (tester) async {
      final container = await inSettings(tester);
      expect(find.text('http://localhost:8000'), findsOneWidget);
      await tapText(tester, 'Forget this server');
      expect(container.read(sessionProvider).value, isA<SignedOut>());
      expect(find.text('Connect to a server'), findsOneWidget);
    });

    testWidgets('the app version is shown', (tester) async {
      await inSettings(tester);
      expect(find.text('App version 1.0.2'), findsOneWidget);
    });
  });

  test('only administration is limited to an owner', () {
    for (final d in destinations) {
      expect(
        d.minRole,
        d.path == '/admin' ? Role.owner : Role.viewer,
        reason: d.path,
      );
    }
  });
}
