import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/core/router.dart';
import 'package:novelist_app/features/admin/provider_dialogs.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show ShadButton, ShadDialog;

import '../support/app_harness.dart';
import '../support/fake_server.dart';
import '../support/fonts.dart';
import '../support/novel_fixtures.dart';

const signedIn = {
  'servers.profiles':
      '[{"id":"p1","name":"Home","url":"http://localhost:8000"}]',
  'servers.active': 'p1',
};

const gateway = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1';
const bare = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa2';
const broken = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa3';

Map<String, Object?> providerJson(
  String id,
  String name, {
  String kind = 'openai-compatible',
  String? url = 'https://gateway.example/v1',
  bool hasKey = true,
  bool? readable = true,
  int version = 1,
}) => {
  'id': id,
  'name': name,
  'provider': kind,
  'base_url': url,
  'has_key': hasKey,
  'key_readable': hasKey ? readable : null,
  'version': version,
  'created_at': '2026-12-16T10:00:00Z',
  'updated_at': '2026-12-16T10:00:00Z',
};

FakeServer providersServer({
  bool secretStore = true,
  int unreadable = 0,
  List<Map<String, Object?>>? providers,
}) {
  final list =
      providers ??
      [
        providerJson(gateway, 'main gateway'),
        providerJson(bare, 'local', kind: 'ollama', url: null, hasKey: false),
        providerJson(broken, 'old', readable: false),
      ];
  return novelServer()
    ..on('GET /v1/admin/providers', (o) => Reply.ok({'items': list}))
    ..on(
      'GET /v1/admin/secret-store',
      (o) => Reply.ok({
        'configured': secretStore,
        'stored_keys': 2,
        'unreadable_keys': unreadable,
      }),
    )
    ..on(
      'POST /v1/admin/providers',
      (o) => Reply(
        201,
        providerJson(
          'new-id',
          (o.data as Map)['name'] as String,
          kind: (o.data as Map)['provider'] as String,
          url: (o.data as Map)['base_url'] as String?,
          hasKey: (o.data as Map)['api_key'] != null,
        ),
      ),
    )
    ..on(
      'PATCH /v1/admin/providers/$gateway',
      (o) => Reply.ok(
        providerJson(gateway, (o.data as Map)['name'] as String, version: 2),
      ),
    )
    ..on(
      'PUT /v1/admin/providers/$gateway/key',
      (o) => Reply.ok(providerJson(gateway, 'main gateway')),
    )
    ..on(
      'DELETE /v1/admin/providers/$gateway/key',
      (o) => Reply.ok(providerJson(gateway, 'main gateway', hasKey: false)),
    )
    ..on('DELETE /v1/admin/providers/$bare', (o) => const Reply(204))
    ..on(
      'DELETE /v1/admin/providers/$broken',
      (o) => Reply.problem(409, 'provider.in_use'),
    )
    ..on(
      'GET /v1/admin/audit',
      (o) => Reply.ok({
        'items': [
          {
            'id': 'a1',
            'at': '2026-12-17T10:00:00Z',
            'token_id': 'tok-1',
            'token_name': 'Ada',
            'action': 'provider.create',
            'target_kind': 'provider',
            'target_id': gateway,
            'fields': ['name', 'base_url', 'api_key'],
          },
        ],
        'next_cursor': null,
      }),
    );
}

Future<void> openProviders(
  WidgetTester tester,
  FakeServer server, {
  Size size = const Size(1400, 2400),
  String section = 'Providers',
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
  await tester.tap(find.text(section));
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label).last);
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Finder inDialog(Finder matching) =>
    find.descendant(of: find.byType(ShadDialog), matching: matching);

int listReads(FakeServer server) => server.requests
    .where((r) => r.method == 'GET' && r.path == '/v1/admin/providers')
    .length;

List<String> sent(FakeServer server) => [
  for (final r in server.requests)
    if (r.method != 'GET') '${r.method} ${r.path}',
];

void main() {
  setUpAll(loadAppFonts);

  test('only https, or http to this computer, is an address', () {
    expect(validBaseUrl('https://gateway.example/v1'), isTrue);
    expect(validBaseUrl('http://localhost:11434'), isTrue);
    expect(validBaseUrl('http://127.0.0.1:8080/v1'), isTrue);
    expect(validBaseUrl('http://gateway.example/v1'), isFalse);
    expect(validBaseUrl('https://user:pw@gateway.example'), isFalse);
    expect(validBaseUrl('https://gateway.example/v1?x=1'), isFalse);
    expect(validBaseUrl('https://gateway.example/#a'), isFalse);
    expect(validBaseUrl('https://gateway.example/a b'), isFalse);
    expect(validBaseUrl('gateway.example'), isFalse);
    expect(validBaseUrl(''), isFalse);
  });

  testWidgets('lists connections with the state of each key', (tester) async {
    await openProviders(tester, providersServer());
    expect(find.text('main gateway'), findsOneWidget);
    expect(find.text('https://gateway.example/v1'), findsWidgets);
    expect(find.text('A key is stored'), findsOneWidget);
    expect(find.text('No key'), findsOneWidget);
    expect(find.text('The stored key cannot be read'), findsOneWidget);
    expect(find.text('Ollama (this network)'), findsOneWidget);
  });

  testWidgets('a server with no secret key says so and offers no key entry', (
    tester,
  ) async {
    await openProviders(tester, providersServer(secretStore: false));
    expect(find.textContaining('no secret key set'), findsOneWidget);
    expect(find.text('Set key'), findsNothing);
    expect(find.text('Replace key'), findsNothing);
  });

  testWidgets('keys that cannot be read are announced', (tester) async {
    await openProviders(tester, providersServer(unreadable: 2));
    expect(find.textContaining('2 stored keys cannot be read'), findsOneWidget);
  });

  testWidgets('a connection is made, with its key sent once and not shown', (
    tester,
  ) async {
    final server = providersServer();
    await openProviders(tester, server);
    await tapText(tester, 'New provider');
    final fields = inDialog(find.byType(EditableText));
    await tester.enterText(fields.at(0), 'second');
    await tester.enterText(fields.at(1), 'https://other.example/v1');
    await tester.enterText(fields.at(2), 'sk-secret-value');
    await tester.tap(inDialog(find.widgetWithText(ShadButton, 'Save')));
    await tester.pumpAndSettle();
    final post = server.requests.singleWhere((r) => r.method == 'POST');
    expect(post.data, {
      'name': 'second',
      'provider': 'openai-compatible',
      'base_url': 'https://other.example/v1',
      'api_key': 'sk-secret-value',
    });
    expect(find.text('sk-secret-value'), findsNothing);
    final reads = server.requests.where(
      (r) => r.method == 'GET' && r.path == '/v1/admin/providers',
    );
    expect(reads.length, greaterThan(1), reason: 'the list was read again');
  });

  testWidgets('a bad name or address is not sent', (tester) async {
    final server = providersServer();
    await openProviders(tester, server);
    await tapText(tester, 'New provider');
    await tester.enterText(
      inDialog(find.byType(EditableText)).at(1),
      'http://gateway.example/v1',
    );
    await tester.tap(inDialog(find.widgetWithText(ShadButton, 'Save')));
    await tester.pumpAndSettle();
    expect(find.text('Give it a name.'), findsOneWidget);
    expect(
      find.text('Use an https:// address; http works only for localhost.'),
      findsOneWidget,
    );
    expect(sent(server), isEmpty);
  });

  testWidgets('a good address with no name is still not sent', (tester) async {
    final server = providersServer();
    await openProviders(tester, server);
    await tapText(tester, 'New provider');
    await tester.enterText(
      inDialog(find.byType(EditableText)).at(1),
      'https://gateway.example/v1',
    );
    await tester.tap(inDialog(find.widgetWithText(ShadButton, 'Save')));
    await tester.pumpAndSettle();
    expect(find.text('Give it a name.'), findsOneWidget);
    expect(sent(server), isEmpty);
  });

  testWidgets('a key is typed hidden, when making a connection and after', (
    tester,
  ) async {
    await openProviders(tester, providersServer());
    await tapText(tester, 'New provider');
    final field = tester.widget<EditableText>(
      inDialog(find.byType(EditableText)).at(2),
    );
    expect(field.obscureText, isTrue);
    await tapText(tester, 'Cancel');
    await tester.tap(find.widgetWithText(ShadButton, 'Replace key').first);
    await tester.pumpAndSettle();
    final again = tester.widget<EditableText>(
      inDialog(find.byType(EditableText)).first,
    );
    expect(again.obscureText, isTrue);
  });

  testWidgets('an OpenAI-compatible connection needs an address', (
    tester,
  ) async {
    final server = providersServer();
    await openProviders(tester, server);
    await tapText(tester, 'New provider');
    await tester.enterText(inDialog(find.byType(EditableText)).at(0), 'x');
    await tester.tap(inDialog(find.widgetWithText(ShadButton, 'Save')));
    await tester.pumpAndSettle();
    expect(
      find.text('This kind of connection needs an address.'),
      findsOneWidget,
    );
    expect(sent(server), isEmpty);
  });

  testWidgets('a connection is renamed against the version last read', (
    tester,
  ) async {
    final server = providersServer();
    await openProviders(tester, server);
    await tester.tap(find.widgetWithText(ShadButton, 'Edit').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      inDialog(find.byType(EditableText)).at(0),
      'renamed',
    );
    await tester.tap(inDialog(find.widgetWithText(ShadButton, 'Save')));
    await tester.pumpAndSettle();
    final patch = server.requests.singleWhere((r) => r.method == 'PATCH');
    expect(patch.headers['If-Match'], '"1"');
    expect((patch.data as Map)['name'], 'renamed');
  });

  testWidgets('a key is replaced and removed', (tester) async {
    final server = providersServer();
    await openProviders(tester, server);
    await tester.tap(find.widgetWithText(ShadButton, 'Replace key').first);
    await tester.pumpAndSettle();
    await tester.enterText(inDialog(find.byType(EditableText)).first, 'sk-new');
    await tester.tap(inDialog(find.widgetWithText(ShadButton, 'Save')));
    await tester.pumpAndSettle();
    final put = server.requests.singleWhere((r) => r.method == 'PUT');
    expect(put.path, '/v1/admin/providers/$gateway/key');
    expect((put.data as Map)['api_key'], 'sk-new');
    await tester.tap(find.widgetWithText(ShadButton, 'Remove key').first);
    await tester.pumpAndSettle();
    expect(sent(server).last, 'DELETE /v1/admin/providers/$gateway/key');
    expect(
      listReads(server),
      greaterThan(2),
      reason: 'read again after a change',
    );
  });

  testWidgets('a connection is deleted only after asking', (tester) async {
    final server = providersServer();
    await openProviders(tester, server);
    await tester.tap(find.widgetWithText(ShadButton, 'Delete').at(1));
    await tester.pumpAndSettle();
    await tapText(tester, 'Cancel');
    expect(sent(server), isEmpty);
    await tester.tap(find.widgetWithText(ShadButton, 'Delete').at(1));
    await tester.pumpAndSettle();
    expect(find.textContaining('Delete “local”?'), findsOneWidget);
    await tester.tap(find.widgetWithText(ShadButton, 'Delete').last);
    await tester.pumpAndSettle();
    expect(sent(server), ['DELETE /v1/admin/providers/$bare']);
  });

  testWidgets('a connection still in use says why it stays', (tester) async {
    final server = providersServer();
    await openProviders(tester, server);
    await tester.tap(find.widgetWithText(ShadButton, 'Delete').at(2));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ShadButton, 'Delete').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('still uses this connection'), findsOneWidget);
    expect(find.text('old'), findsOneWidget);
  });

  testWidgets('the Changes list shows who changed which fields', (
    tester,
  ) async {
    await openProviders(tester, providersServer(), section: 'Changes');
    expect(find.text('provider.create'), findsOneWidget);
    expect(find.text('by Ada'), findsOneWidget);
    expect(find.text('name, base_url, api_key'), findsOneWidget);
    expect(find.textContaining('sk-'), findsNothing);
  });

  testWidgets('a non-owner is told and nothing is asked', (tester) async {
    final server = providersServer();
    server.on('GET /v1/me', (o) => Reply.ok(FakeServer.meJson(role: 'editor')));
    final container = await pumpApp(
      tester,
      server: server,
      prefs: signedIn,
      tokens: const {'p1': 'nvl_good'},
      size: const Size(1400, 2000),
    );
    container.read(routerProvider).go('/admin/providers');
    await tester.pumpAndSettle();
    expect(find.text('Administration needs an owner token.'), findsOneWidget);
    expect(
      server.requests.where((r) => r.path.startsWith('/v1/admin')),
      isEmpty,
    );
  });

  testWidgets('the Providers page fits a phone', (tester) async {
    await openProviders(tester, providersServer(), size: const Size(360, 780));
    await tapText(tester, 'New provider');
  });
}
