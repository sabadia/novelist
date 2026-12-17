// The app against a real API and worker (see scripts/e2e_app.sh): pair a
// device, make a novel, write in it, export it, use the owner's pages, sign
// out. No model is called, so nothing is generated: that part is covered with
// scripted models on the server side and with a fake server in the app's tests.
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:novelist_app/app.dart';
import 'package:novelist_app/core/preferences.dart';
import 'package:novelist_app/design/theme_settings.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/auth/token_store.dart';
import 'package:shadcn_ui/shadcn_ui.dart'
    show LucideIcons, ShadButton, ShadDialog;
import 'package:shared_preferences/shared_preferences.dart';

import '../test/support/fonts.dart';

const serverUrl = String.fromEnvironment('NOVELIST_E2E_URL');
const pairingCode = String.fromEnvironment('NOVELIST_E2E_PAIRING');

String onScreen() {
  final seen = <String>[];
  for (final element in find.byType(Text).evaluate()) {
    final text = (element.widget as Text).data;
    if (text != null && text.trim().isNotEmpty) seen.add(text.trim());
  }
  return seen.take(60).join(' | ');
}

/// Waits, in real time, for something the server has to answer.
Future<void> until(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 45),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tick(tester);
    if (finder.evaluate().isNotEmpty) return;
  }
  fail(
    'Never saw ${finder.describeMatch(Plurality.one)}. On screen: ${onScreen()}',
  );
}

/// Lets real time pass (the server answers in real time), then draws a frame.
Future<void> tick(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 120)),
  );
  await tester.pump(const Duration(milliseconds: 120));
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tick(tester);
  }
}

Future<void> tapText(
  WidgetTester tester,
  String label, {
  bool last = false,
}) async {
  await until(tester, find.text(label));
  final finder = last ? find.text(label).last : find.text(label).first;
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await settle(tester);
}

Future<void> typeInto(WidgetTester tester, int field, String text) async {
  await tester.enterText(find.byType(EditableText).at(field), text);
  await tester.pump();
}

/// Types into the scene's prose field and checks the field took it. The first
/// text field on the page is the prose field; a real window's text input needs
/// the field focused first, so it is tapped, and what it holds is read back.
Future<void> typeProse(WidgetTester tester, String text) async {
  final field = find.byType(EditableText).first;
  for (var attempt = 1; attempt <= 5; attempt++) {
    await tester.tap(field);
    await settle(tester);
    await tester.enterText(field, text);
    await settle(tester);
    final held = tester.widget<EditableText>(field).controller.text;
    if (held == text) return;
    // ignore: avoid_print
    print(
      'E2E typing attempt $attempt: the field holds "$held", wanted "$text"',
    );
  }
  fail('The prose field never took the typed text. On screen: ${onScreen()}');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // On a real device the app's own fonts are already there; on Flutter's test device
  // every character would be a square without them.
  setUpAll(() async {
    if (Platform.environment.containsKey('FLUTTER_TEST')) await loadAppFonts();
  });

  testWidgets('pair, write, export, administer, sign out', (tester) async {
    expect(serverUrl, isNotEmpty, reason: 'run it through scripts/e2e_app.sh');
    HttpOverrides.global = null; // a real network, also on the VM test device
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // The test reads English, whatever language the machine is set to.
    SharedPreferences.setMockInitialValues({'ui.locale': 'english'});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appVersionProvider.overrideWithValue('1.3.0'),
        // Nothing of this run goes into the machine's keychain.
        persistentTokenStoreProvider.overrideWithValue(MemoryTokenStore()),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const NovelistApp(),
      ),
    );

    // Sign in with a one-time pairing code.
    await until(tester, find.text('Connect to a server'));
    await typeInto(tester, 0, serverUrl);
    await tapText(tester, 'Check server');
    await until(tester, find.textContaining('Connected to Novelist'));
    await tapText(tester, 'Pairing code', last: true);
    await typeInto(tester, 2, pairingCode);
    await tapText(tester, 'Sign in');
    await until(tester, find.text('New novel'));
    expect(container.read(sessionProvider).value, isA<SignedIn>());

    // A novel.
    await tapText(tester, 'New novel');
    await typeInto(tester, 0, 'The Ferry');
    await typeInto(tester, 1, 'A clerk learns who rings the bell.');
    await tapText(tester, 'Create novel');
    await until(tester, find.text('Overview'));

    // An outline: a chapter, and a scene in it.
    await tapText(tester, 'Outline');
    await tapText(tester, 'Add chapter');
    await typeInto(tester, 0, 'Arrival');
    await typeInto(tester, 1, 'The ferry comes in.');
    await tapText(tester, 'Save changes');
    await until(tester, find.text('Arrival'));
    await tapText(tester, 'Arrival');
    await tapText(tester, 'Add scene');
    await typeInto(tester, 0, 'Mara counts the ropes at dusk.');
    await tapText(tester, 'Save changes');
    await until(tester, find.textContaining('Mara counts the ropes'));

    // Writing by hand, twice: each save is a new revision.
    await tapText(tester, 'Write');
    await until(tester, find.byIcon(LucideIcons.chevronsUpDown));
    await tester.tap(find.byIcon(LucideIcons.chevronsUpDown));
    await settle(tester);
    await tapText(tester, 'Scene 1', last: true);
    await until(tester, find.byType(EditableText));
    await typeProse(
      tester,
      'The ferry came in at dusk. Mara counted the ropes.',
    );
    await tapText(tester, 'Save revision');
    await until(tester, find.textContaining('Saved as a new revision'));
    await typeProse(
      tester,
      'The ferry came in at dusk. Mara counted the ropes twice.',
    );
    await tapText(tester, 'Save revision');
    await until(tester, find.textContaining('Saved as a new revision'));

    // Reading it back from the server.
    await tapText(tester, 'Read');
    await until(tester, find.textContaining('counted the ropes twice'));

    // An export, which the worker makes.
    await tapText(tester, 'Exports');
    await tapText(tester, 'Make an export');
    await until(
      tester,
      find.text('Go to exports'),
      timeout: const Duration(seconds: 90),
    );
    expect(
      find.text('Finished'),
      findsWidgets,
      reason: 'the worker finished it',
    );
    await tapText(tester, 'Go to exports');
    await until(tester, find.text('Download'));
    expect(find.textContaining('the-ferry'), findsWidgets);

    // The owner's pages.
    await tapText(tester, 'Admin');
    await until(tester, find.textContaining('worker'));
    await tapText(tester, 'Access');
    await tapText(tester, 'New token');
    final dialog = find.byType(ShadDialog);
    await until(tester, dialog);
    await tester.enterText(
      find.descendant(of: dialog, matching: find.byType(EditableText)).first,
      'tablet',
    );
    await tester.pump();
    await tester.tap(
      find.descendant(
        of: dialog,
        matching: find.widgetWithText(ShadButton, 'New token'),
      ),
    );
    await until(tester, find.text('Copy the token now'));
    expect(find.textContaining('nvl_'), findsWidgets, reason: 'shown once');
    await tapText(tester, 'Close');
    await until(tester, find.text('tablet'));
    expect(
      find.textContaining('nvl_'),
      findsNothing,
      reason: 'never shown again',
    );

    // Settings, then out.
    await tapText(tester, 'Settings');
    await tapText(tester, 'Dark');
    expect(
      container.read(themeSettingsProvider).mode,
      ThemeMode.dark,
      reason: 'the choice is kept',
    );
    await tapText(tester, 'Sign out');
    await until(tester, find.text('Connect to a server'));
    expect(container.read(sessionProvider).value, isA<SignedOut>());
  });
}
