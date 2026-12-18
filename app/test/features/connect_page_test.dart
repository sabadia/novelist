import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../support/app_harness.dart';
import '../support/fake_server.dart';

FakeServer server() => FakeServer.healthy()
  ..reply(
    'GET /v1/novels',
    Reply.ok({'items': <Object?>[], 'next_cursor': null}),
  )
  ..on('GET /v1/me', (o) {
    if (o.headers['Authorization'] == 'Bearer nvl_good') {
      return Reply.ok(FakeServer.meJson());
    }
    return Reply.problem(401, 'auth.invalid_token');
  })
  ..on('POST /v1/pair/redeem', (o) {
    final code = (o.data as Map)['code'] as String;
    if (code.replaceAll('-', '') == 'K7M2P9QXDT') {
      return const Reply(201, {
        'token': 'nvl_good',
        'id': 't',
        'name': 'phone',
        'role': 'editor',
        'revoked': false,
        'grants': <String, Object?>{},
        'adult_content': false,
        'adult_content_at': null,
        'agent': false,
      });
    }
    return Reply.problem(401, 'pair.invalid_code');
  });

Future<void> typeInto(WidgetTester tester, int field, String text) async {
  await tester.enterText(find.byType(EditableText).at(field), text);
  await tester.pump();
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).first);
  await tester.tap(find.text(text).first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('signed out, the app opens on the connection page', (
    tester,
  ) async {
    await pumpApp(tester, server: server());
    expect(find.text('Connect to a server'), findsOneWidget);
    expect(find.text('Check server'), findsOneWidget);
    expect(
      find.text('Sign in'),
      findsNothing,
      reason: 'not before the server is checked',
    );
  });

  testWidgets('an empty or odd address is explained, and nothing is sent', (
    tester,
  ) async {
    final fake = server();
    await pumpApp(tester, server: fake);
    await tapText(tester, 'Check server');
    expect(find.text("Enter the server's address."), findsOneWidget);

    await typeInto(tester, 0, 'ftp://novelist.example');
    await tapText(tester, 'Check server');
    expect(
      find.text('Use an address that starts with http:// or https://.'),
      findsOneWidget,
    );
    expect(fake.requests, isEmpty);
  });

  testWidgets('plain http to another machine is warned about', (tester) async {
    await pumpApp(tester, server: server());
    await typeInto(tester, 0, 'http://novelist.example');
    await tapText(tester, 'Check server');
    expect(find.textContaining('plain http'), findsOneWidget);
  });

  testWidgets('a server that cannot be reached says so, with no sign-in form', (
    tester,
  ) async {
    await pumpApp(
      tester,
      server: DeadServer(
        (o) => DioException(
          requestOptions: o,
          type: DioExceptionType.connectionError,
          error: 'refused',
        ),
      ),
    );
    await typeInto(tester, 0, 'localhost:8000');
    await tapText(tester, 'Check server');
    expect(find.textContaining('Cannot reach the server'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
  });

  testWidgets('a healthy server shows its version and the sign-in form', (
    tester,
  ) async {
    await pumpApp(tester, server: server());
    await typeInto(tester, 0, 'localhost:8000');
    await tapText(tester, 'Check server');
    expect(find.text('Connected to Novelist 1.0.2.'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Token'), findsOneWidget);
    expect(find.text('Pairing code'), findsWidgets);
  });

  testWidgets('a server that needs a newer app blocks sign-in', (tester) async {
    await pumpApp(
      tester,
      server: FakeServer.healthy(minApp: '2.0.0'),
      appVersion: '1.0.2',
    );
    await typeInto(tester, 0, 'localhost:8000');
    await tapText(tester, 'Check server');
    expect(find.textContaining('needs app version 2.0.0'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
  });

  testWidgets('a token signs in and the app moves on', (tester) async {
    final container = await pumpApp(tester, server: server());
    await typeInto(tester, 0, 'localhost:8000');
    await tapText(tester, 'Check server');
    await typeInto(tester, 2, 'nvl_good');
    await tapText(tester, 'Sign in');
    expect(container.read(sessionProvider).value, isA<SignedIn>());
    expect(find.text('Ada'), findsOneWidget);
    expect(find.text('Novels'), findsWidgets);
    expect(find.text('Connect to a server'), findsNothing);
  });

  testWidgets('a wrong token is explained and the form stays', (tester) async {
    final container = await pumpApp(tester, server: server());
    await typeInto(tester, 0, 'localhost:8000');
    await tapText(tester, 'Check server');
    await typeInto(tester, 2, 'nvl_nope');
    await tapText(tester, 'Sign in');
    expect(find.textContaining('That token is not valid'), findsOneWidget);
    expect(container.read(sessionProvider).value, isA<SignedOut>());
  });

  testWidgets('an empty token is caught before anything is sent', (
    tester,
  ) async {
    final fake = server();
    await pumpApp(tester, server: fake);
    await typeInto(tester, 0, 'localhost:8000');
    await tapText(tester, 'Check server');
    final before = fake.requests.length;
    await tapText(tester, 'Sign in');
    expect(find.text('Paste a token.'), findsOneWidget);
    expect(fake.requests.length, before);
  });

  testWidgets('a pairing code signs in, and a short one is caught early', (
    tester,
  ) async {
    final container = await pumpApp(tester, server: server());
    await typeInto(tester, 0, 'localhost:8000');
    await tapText(tester, 'Check server');
    await tester.tap(find.text('Pairing code').last);
    await tester.pumpAndSettle();
    await typeInto(tester, 2, 'K7M2');
    await tapText(tester, 'Sign in');
    expect(
      find.text('A pairing code is ten letters and digits.'),
      findsOneWidget,
    );

    await typeInto(tester, 2, 'k7m2p-9qxdt');
    await tapText(tester, 'Sign in');
    expect(container.read(sessionProvider).value, isA<SignedIn>());
  });

  testWidgets('a revoked saved token lands here with the reason', (
    tester,
  ) async {
    await pumpApp(
      tester,
      server: server(),
      prefs: const {
        'servers.profiles':
            '[{"id":"p1","name":"Home","url":"http://localhost:8000"}]',
        'servers.active': 'p1',
      },
      tokens: const {'p1': 'nvl_revoked'},
    );
    expect(find.textContaining('no longer accepts your token'), findsOneWidget);
    expect(find.text('http://localhost:8000'), findsWidgets);
  });

  testWidgets('a saved good token skips this page entirely', (tester) async {
    await pumpApp(
      tester,
      server: server(),
      prefs: const {
        'servers.profiles':
            '[{"id":"p1","name":"Home","url":"http://localhost:8000"}]',
        'servers.active': 'p1',
      },
      tokens: const {'p1': 'nvl_good'},
    );
    expect(find.text('Connect to a server'), findsNothing);
    expect(find.text('Ada'), findsOneWidget);
    expect(find.text('Novels'), findsWidgets);
  });

  testWidgets('signing out returns to the connection page', (tester) async {
    await pumpApp(
      tester,
      server: server(),
      prefs: const {
        'servers.profiles':
            '[{"id":"p1","name":"Home","url":"http://localhost:8000"}]',
        'servers.active': 'p1',
      },
      tokens: const {'p1': 'nvl_good'},
    );
    await tapText(tester, 'Sign out');
    expect(find.text('Connect to a server'), findsOneWidget);
  });

  testWidgets('the page is in Bangla when the device is', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('bn')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await pumpApp(tester, server: server());
    expect(find.text('একটি সার্ভারে সংযুক্ত হন'), findsOneWidget);
    expect(find.text('সার্ভার পরীক্ষা করুন'), findsOneWidget);
    // Shadcn's own strings fall back to English, ours are Bangla.
    expect(find.byType(ShadButton), findsWidgets);
  });
}
