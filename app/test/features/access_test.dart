import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/core/router.dart';
import 'package:novelist_app/features/admin/token_dialogs.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shadcn_ui/shadcn_ui.dart'
    show ShadButton, ShadDialog, ShadSwitch;

import '../support/app_harness.dart';
import '../support/fake_server.dart';
import '../support/fonts.dart';
import '../support/novel_fixtures.dart';

const signedIn = {
  'servers.profiles':
      '[{"id":"p1","name":"Home","url":"http://localhost:8000"}]',
  'servers.active': 'p1',
};

const other = 'dddddddd-dddd-4ddd-8ddd-ddddddddddd1';
const second = 'dddddddd-dddd-4ddd-8ddd-ddddddddddd2';

Map<String, Object?> tokenJson(
  String id,
  String name, {
  String role = 'editor',
  bool revoked = false,
  String? expires,
  Map<String, String> grants = const {},
  bool adult = false,
}) => {
  'id': id,
  'name': name,
  'role': role,
  'revoked': revoked,
  'created_at': '2026-12-16T10:00:00Z',
  'expires_at': expires,
  'grants': grants,
  'adult_content': adult,
  'adult_content_at': adult ? '2026-12-16T10:00:00Z' : null,
  'agent': false,
};

FakeServer accessServer({
  String role = 'owner',
  bool adultOn = false,
  List<Map<String, Object?>>? tokens,
}) {
  final list =
      tokens ??
      [
        tokenJson('tok-1', 'Ada', role: 'owner'),
        tokenJson(
          other,
          'phone',
          expires: '2027-01-15T10:00:00Z',
          grants: {novelId: 'viewer'},
        ),
        tokenJson(second, 'old laptop', revoked: true),
      ];
  return novelServer(role: role)
    ..reply(
      'GET /v1/info',
      Reply.ok(
        FakeServer.infoJson(
          features: {
            'pairing': true,
            'worker_status': true,
            'adult_content': adultOn,
          },
        ),
      ),
    )
    ..on('GET /v1/tokens', (o) => Reply.ok(page(list)))
    ..on(
      'POST /v1/tokens',
      (o) => Reply(201, {
        ...tokenJson('new-id', (o.data as Map)['name'] as String),
        'token': 'nvl_secret_value_once',
      }),
    )
    ..on(
      'POST /v1/pairing-codes',
      (o) => Reply(201, {
        'code': 'K7M2-P9QX-DT',
        'expires_at': '2026-12-17T12:10:00Z',
        'name': (o.data as Map)['name'],
        'role': (o.data as Map)['role'],
      }),
    )
    ..on('DELETE /v1/tokens/$other', (o) => const Reply(204))
    ..on(
      'PUT /v1/tokens/$other/adult-content',
      (o) => Reply.ok(tokenJson(other, 'phone', adult: true)),
    )
    ..on(
      'PUT /v1/tokens/$other/grants/$novelId',
      (o) => Reply.ok(tokenJson(other, 'phone')),
    )
    ..on('DELETE /v1/tokens/$other/grants/$novelId', (o) => const Reply(204));
}

Future<void> openAccess(
  WidgetTester tester,
  FakeServer server, {
  Size size = const Size(1400, 2000),
}) async {
  await pumpApp(
    tester,
    server: server,
    prefs: signedIn,
    tokens: const {'p1': 'nvl_good'},
    size: size,
  );
  await tester.tap(find.text('Admin').first);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Access'));
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label).last);
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Finder inDialog(Finder matching) =>
    find.descendant(of: find.byType(ShadDialog), matching: matching);

List<String> sent(FakeServer server) => [
  for (final r in server.requests)
    if (r.method != 'GET') '${r.method} ${r.path}',
];

void main() {
  setUpAll(loadAppFonts);

  testWidgets('lists tokens with role, expiry and reach', (tester) async {
    await openAccess(tester, accessServer());
    expect(find.text('phone'), findsOneWidget);
    expect(find.text('Reaches every novel'), findsOneWidget);
    expect(find.text('Reaches 1 novel'), findsOneWidget);
    expect(find.text('Does not expire'), findsWidgets);
    expect(find.textContaining('Expires '), findsOneWidget);
    expect(find.text('Revoked'), findsOneWidget);
    expect(find.text('This device'), findsOneWidget);
  });

  testWidgets('only an owner sees Administration, and others are told', (
    tester,
  ) async {
    await pumpApp(
      tester,
      server: accessServer(role: 'editor'),
      prefs: signedIn,
      tokens: const {'p1': 'nvl_good'},
      size: const Size(1400, 2000),
    );
    expect(find.text('Admin'), findsNothing);
  });

  testWidgets('a non-owner who opens the address is told, and sees no tokens', (
    tester,
  ) async {
    final server = accessServer(role: 'editor');
    final container = await pumpApp(
      tester,
      server: server,
      prefs: signedIn,
      tokens: const {'p1': 'nvl_good'},
      size: const Size(1400, 2000),
    );
    container.read(routerProvider).go('/admin/access');
    await tester.pumpAndSettle();
    expect(find.text('Administration needs an owner token.'), findsOneWidget);
    expect(find.text('phone'), findsNothing);
    expect(server.requests.where((r) => r.path == '/v1/tokens'), isEmpty);
  });

  testWidgets('a token is made, and its secret is shown once', (tester) async {
    final server = accessServer();
    await openAccess(tester, server);
    await tapText(tester, 'New token');
    await tester.enterText(inDialog(find.byType(EditableText)).at(0), 'tablet');
    await tester.enterText(inDialog(find.byType(EditableText)).at(1), '30');
    await tester.tap(inDialog(find.widgetWithText(ShadButton, 'New token')));
    await tester.pumpAndSettle();
    final post = server.requests.singleWhere((r) => r.method == 'POST');
    expect(post.data, {
      'name': 'tablet',
      'role': 'editor',
      'expires_in_days': 30,
      'adult_content': false,
      'agent': false,
    });
    expect(find.text('Copy the token now'), findsOneWidget);
    expect(find.text('nvl_secret_value_once'), findsOneWidget);
    await tapText(tester, 'Close');
    expect(find.text('nvl_secret_value_once'), findsNothing);
    final lists = server.requests.where(
      (r) => r.path == '/v1/tokens' && r.method == 'GET',
    );
    expect(lists.length, greaterThan(1), reason: 'the list was read again');
  });

  testWidgets('a bad name or expiry is not sent', (tester) async {
    final server = accessServer();
    await openAccess(tester, server);
    await tapText(tester, 'New token');
    await tester.enterText(inDialog(find.byType(EditableText)).at(1), 'soon');
    await tester.tap(inDialog(find.widgetWithText(ShadButton, 'New token')));
    await tester.pumpAndSettle();
    expect(find.text('Give it a name.'), findsOneWidget);
    expect(find.text('A whole number of days from 1 to 3650.'), findsOneWidget);
    expect(sent(server), isEmpty);
  });

  testWidgets('a good name with a bad expiry is still not sent', (
    tester,
  ) async {
    final server = accessServer();
    await openAccess(tester, server);
    await tapText(tester, 'New token');
    await tester.enterText(inDialog(find.byType(EditableText)).at(0), 'tablet');
    for (final bad in ['soon', '0', '3651', '-5', '2.5']) {
      await tester.enterText(inDialog(find.byType(EditableText)).at(1), bad);
      await tester.tap(inDialog(find.widgetWithText(ShadButton, 'New token')));
      await tester.pumpAndSettle();
      expect(sent(server), isEmpty, reason: bad);
      expect(
        find.text('A whole number of days from 1 to 3650.'),
        findsOneWidget,
      );
    }
  });

  testWidgets(
    'a pairing code comes with a QR code that holds server and code',
    (tester) async {
      final server = accessServer();
      await openAccess(tester, server);
      await tapText(tester, 'Pair a device');
      await tester.enterText(
        inDialog(find.byType(EditableText)).at(0),
        'phone 2',
      );
      await tester.tap(
        inDialog(find.widgetWithText(ShadButton, 'Pair a device')),
      );
      await tester.pumpAndSettle();
      expect((server.requests.last.data as Map)['name'], 'phone 2');
      expect(find.text('K7M2-P9QX-DT'), findsOneWidget);
      expect(
        find.byKey(
          ValueKey(PairingDialog.link('http://localhost:8000', 'K7M2-P9QX-DT')),
        ),
        findsOneWidget,
      );
      expect(find.byType(QrImageView), findsOneWidget);
      expect(
        PairingDialog.link('http://h:1', 'AB-CD'),
        'novelist://pair?server=http%3A%2F%2Fh%3A1&code=AB-CD',
      );
    },
  );

  testWidgets('a token is revoked only after asking', (tester) async {
    final server = accessServer();
    await openAccess(tester, server);
    await tapText(tester, 'Revoke');
    await tapText(tester, 'Cancel');
    expect(sent(server), isEmpty);
    await tapText(tester, 'Revoke');
    expect(find.textContaining('Revoke “phone”?'), findsOneWidget);
    await tester.tap(find.widgetWithText(ShadButton, 'Revoke').last);
    await tester.pumpAndSettle();
    expect(sent(server), ['DELETE /v1/tokens/$other']);
  });

  testWidgets('the token in use cannot be revoked from here', (tester) async {
    await openAccess(
      tester,
      accessServer(tokens: [tokenJson('tok-1', 'Ada', role: 'owner')]),
    );
    expect(find.text('Revoke'), findsNothing);
  });

  testWidgets('the novels a token reaches can be changed', (tester) async {
    final server = accessServer();
    await openAccess(tester, server);
    await tapText(tester, 'Novels');
    expect(find.text('The Lighthouse'), findsWidgets);
    await tapText(tester, 'Remove');
    expect(sent(server), ['DELETE /v1/tokens/$other/grants/$novelId']);
    expect(find.text('None: this token reaches no novel.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('grant-novel')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('The Lighthouse').last);
    await tester.pumpAndSettle();
    await tapText(tester, 'Add');
    expect(sent(server).last, 'PUT /v1/tokens/$other/grants/$novelId');
    final put = server.requests.lastWhere((r) => r.method == 'PUT');
    expect((put.data as Map)['role'], 'editor');
  });

  testWidgets(
    'explicit-novel consent is offered only where the server has it',
    (tester) async {
      await openAccess(tester, accessServer());
      expect(find.byType(ShadSwitch), findsNothing);
      await tester.pumpWidget(const SizedBox());
      final server = accessServer(adultOn: true);
      await openAccess(tester, server);
      expect(find.text('Explicit novels not allowed'), findsWidgets);
      final phoneSwitch = find.byType(ShadSwitch).at(1);
      await tester.ensureVisible(phoneSwitch);
      // The label beside the switch does not toggle it: tap the switch itself.
      await tester.tapAt(tester.getTopLeft(phoneSwitch) + const Offset(16, 12));
      await tester.pumpAndSettle();
      expect(sent(server), ['PUT /v1/tokens/$other/adult-content']);
      final put = server.requests.lastWhere((r) => r.method == 'PUT');
      expect((put.data as Map)['allowed'], true);
    },
  );

  testWidgets('the Access page fits a phone', (tester) async {
    await openAccess(tester, accessServer(), size: const Size(360, 780));
    await tapText(tester, 'Novels');
  });
}
