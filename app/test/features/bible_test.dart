import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/features/bible/entity_dialog.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show ShadButton;

import '../support/app_harness.dart';
import '../support/fake_server.dart';
import '../support/novel_fixtures.dart';

const signedIn = {
  'servers.profiles':
      '[{"id":"p1","name":"Home","url":"http://localhost:8000"}]',
  'servers.active': 'p1',
};

const mira = '88888888-8888-4888-8888-888888888881';
const listPath = 'GET /v1/novels/$novelId/entities';
const onePath = '/v1/novels/$novelId/entities/$mira';
const rulesPath = '/v1/novels/$novelId/rules';
const arcsPath = '/v1/novels/$novelId/arcs';

Map<String, Object?> entityJson({
  String id = mira,
  String kind = 'character',
  String name = 'Mira',
  List<String> aliases = const ['The keeper'],
  String description = 'Keeps the light.',
  int version = 2,
}) => {
  'id': id,
  'novel_id': novelId,
  'kind': kind,
  'name': name,
  'aliases': aliases,
  'description': description,
  'version': version,
};

FakeServer bibleServer({
  String role = 'owner',
  List<Map<String, Object?>>? entities,
  List<String> rules = const ['The sea is never crossed at night.'],
}) =>
    novelServer(
        role: role,
        grants: role == 'owner' ? const {} : {novelId: role},
      )
      ..reply(
        listPath,
        Reply.ok(
          page(
            entities ??
                [
                  entityJson(),
                  entityJson(
                    id: '88888888-8888-4888-8888-888888888882',
                    kind: 'location',
                    name: 'Harbour',
                    aliases: [],
                  ),
                ],
          ),
        ),
      )
      ..reply('GET $rulesPath', Reply.ok({'items': rules, 'version': 3}))
      ..reply('GET $arcsPath', Reply.ok({'items': <String>[], 'version': 3}))
      ..on('PUT $rulesPath', (o) => Reply.ok({'items': rules, 'version': 4}));

Future<void> openBible(WidgetTester tester, FakeServer server) async {
  await pumpApp(
    tester,
    server: server,
    prefs: signedIn,
    tokens: const {'p1': 'nvl_good'},
    size: const Size(1300, 1800),
  );
  await tester.tap(find.text('The Lighthouse').first);
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Bible'));
  await tester.tap(find.text('Bible'));
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label).last);
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Finder field(int index) => find.byType(EditableText).at(index);

List<String> sent(FakeServer server) => [
  for (final r in server.requests)
    if (r.method != 'GET') '${r.method} ${r.path}',
];

void main() {
  group('entries', () {
    testWidgets('are listed by kind with other names', (tester) async {
      await openBible(tester, bibleServer());
      expect(find.text('Mira'), findsOneWidget);
      expect(find.text('Also: The keeper'), findsOneWidget);
      expect(find.text('Harbour'), findsNothing, reason: 'a place');
      await tapText(tester, 'Places');
      expect(find.text('Harbour'), findsOneWidget);
      expect(find.text('Mira'), findsNothing);
    });

    testWidgets('a viewer reads and cannot change them', (tester) async {
      await openBible(tester, bibleServer(role: 'viewer'));
      expect(find.text('Mira'), findsOneWidget);
      expect(find.text('Add'), findsNothing);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Delete'), findsNothing);
    });

    testWidgets('a new one is added with the kind of the list', (tester) async {
      final server = bibleServer()
        ..on(
          'POST /v1/novels/$novelId/entities',
          (o) => Reply(201, entityJson()),
        );
      await openBible(tester, server);
      await tapText(tester, 'Places');
      await tapText(tester, 'Add');
      expect(find.text('New entry: Place'), findsOneWidget);
      await tester.enterText(field(0), '  Old Quay  ');
      await tester.enterText(field(1), 'The quay\n\n  Stone steps ');
      await tester.enterText(field(2), 'Where the ferry ties up.');
      await tapText(tester, 'Save changes');
      final post = server.requests.singleWhere((r) => r.method == 'POST');
      final body = post.data as Map;
      expect(body['kind'], 'location');
      expect(body['name'], 'Old Quay');
      expect(body['aliases'], ['The quay', 'Stone steps']);
      expect(body['description'], 'Where the ferry ties up.');
      expect(find.byType(EditableText), findsNothing, reason: 'closed');
    });

    testWidgets('a name is required and the sizes are checked', (tester) async {
      final server = bibleServer();
      await openBible(tester, server);
      await tapText(tester, 'Add');
      await tester.enterText(field(1), List.filled(51, 'x').join('\n'));
      await tapText(tester, 'Save changes');
      expect(find.text('This is required.'), findsOneWidget);
      expect(find.text('At most 50 other names.'), findsOneWidget);
      await tester.enterText(field(0), 'n' * 201);
      await tester.pumpAndSettle();
      expect(
        find.text('At most 200 characters (201 entered).'),
        findsOneWidget,
      );
      await tapText(tester, 'Save changes');
      expect(sent(server), isEmpty);
    });

    testWidgets('an edit is sent with the version read', (tester) async {
      final server = bibleServer()
        ..on('PATCH $onePath', (o) => Reply.ok(entityJson(version: 3)));
      await openBible(tester, server);
      await tapText(tester, 'Edit');
      await tester.enterText(field(2), 'Keeps the light, and a ledger.');
      await tapText(tester, 'Save changes');
      final patch = server.requests.singleWhere((r) => r.method == 'PATCH');
      expect(patch.headers['If-Match'], '"2"');
      expect(
        (patch.data as Map)['description'],
        'Keeps the light, and a ledger.',
      );
      expect((patch.data as Map)['aliases'], ['The keeper']);
    });

    testWidgets('a stale edit offers theirs and saves on top of it', (
      tester,
    ) async {
      var tries = 0;
      final server = bibleServer()
        ..on('PATCH $onePath', (o) {
          tries++;
          return tries == 1
              ? Reply.problem(412, 'manuscript.stale_version')
              : Reply.ok(entityJson(version: 6));
        })
        ..reply(
          'GET $onePath',
          Reply.ok(entityJson(name: 'Mira Sen', version: 5)),
        );
      await openBible(tester, server);
      await tapText(tester, 'Edit');
      await tester.enterText(field(0), 'My name for her');
      await tapText(tester, 'Save changes');
      expect(find.textContaining('Someone changed this entry'), findsOneWidget);
      await tapText(tester, 'Load their version');
      expect(tester.widget<EditableText>(field(0)).controller.text, 'Mira Sen');
      await tapText(tester, 'Save changes');
      final last = server.requests.lastWhere((r) => r.method == 'PATCH');
      expect(last.headers['If-Match'], '"5"');
    });

    testWidgets('deleting asks first and sends the version', (tester) async {
      final server = bibleServer()
        ..on('DELETE $onePath', (o) => const Reply(204));
      await openBible(tester, server);
      await tapText(tester, 'Delete');
      expect(find.text('Delete “Mira”?'), findsOneWidget);
      await tapText(tester, 'Cancel');
      expect(sent(server), isEmpty);
      await tapText(tester, 'Delete');
      await tapText(tester, 'Delete');
      final delete = server.requests.singleWhere((r) => r.method == 'DELETE');
      expect(delete.headers['If-Match'], '"2"');
    });

    testWidgets('an entry the facts still use stays, and says why', (
      tester,
    ) async {
      final server = bibleServer()
        ..on(
          'DELETE $onePath',
          (o) => Reply.problem(409, 'manuscript.entity_in_use'),
        );
      await openBible(tester, server);
      await tapText(tester, 'Delete');
      await tapText(tester, 'Delete');
      expect(find.textContaining('facts still refer'), findsOneWidget);
      expect(find.textContaining('A job is working'), findsNothing);
    });
  });

  group('rules and arcs', () {
    testWidgets('are saved whole, with the novel version', (tester) async {
      final server = bibleServer();
      await openBible(tester, server);
      await tapText(tester, 'World rules');
      await tapText(tester, 'Add a line');
      await tester.enterText(field(1), '  Lamps burn until dawn.  ');
      await tapText(tester, 'Save changes');
      final put = server.requests.singleWhere((r) => r.method == 'PUT');
      expect(put.headers['If-Match'], '"3"');
      expect((put.data as Map)['items'], [
        'The sea is never crossed at night.',
        'Lamps burn until dawn.',
      ]);
    });

    testWidgets('a removed line is not sent, a blank one stops the save', (
      tester,
    ) async {
      final server = bibleServer(rules: ['one', 'two']);
      await openBible(tester, server);
      await tapText(tester, 'World rules');
      await tapText(tester, 'Add a line');
      await tapText(tester, 'Save changes');
      expect(find.text('Write something or remove the line.'), findsOneWidget);
      expect(sent(server), isEmpty);
      // Remove the blank line, then the first one.
      await tester.tap(find.text('Remove').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove').first);
      await tester.pumpAndSettle();
      await tapText(tester, 'Save changes');
      final put = server.requests.singleWhere((r) => r.method == 'PUT');
      expect((put.data as Map)['items'], ['two']);
    });

    testWidgets('a stale save is explained', (tester) async {
      final server = bibleServer()
        ..on(
          'PUT $rulesPath',
          (o) => Reply.problem(412, 'manuscript.stale_version'),
        );
      await openBible(tester, server);
      await tapText(tester, 'World rules');
      await tapText(tester, 'Save changes');
      expect(find.textContaining('Someone changed this'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('a viewer sees them without buttons', (tester) async {
      await openBible(tester, bibleServer(role: 'viewer'));
      await tapText(tester, 'World rules');
      expect(find.text('The sea is never crossed at night.'), findsOneWidget);
      expect(find.text('Save changes'), findsNothing);
      expect(find.byType(ShadButton).evaluate(), isNotEmpty);
      expect(find.text('Remove'), findsNothing);
    });

    testWidgets('arcs have their own list', (tester) async {
      await openBible(tester, bibleServer());
      await tapText(tester, 'Story arcs');
      expect(find.text('Nothing here yet.'), findsOneWidget);
    });
  });

  group('threads and foreshadowing', () {
    const threads = '/v1/novels/$novelId/threads';
    const foreshadowing = '/v1/novels/$novelId/foreshadowing';
    const item = '99999999-9999-4999-8999-999999999991';

    Map<String, Object?> itemJson(
      String text, {
      String id = item,
      int opensAt = 0,
      int? resolvedAt,
      int position = 1,
    }) => {
      'id': id,
      'text': text,
      'opens_at': opensAt,
      'resolved_at': resolvedAt,
      'state': resolvedAt == null ? 'open' : 'resolved',
      'position': position,
    };

    FakeServer storyServer({String role = 'owner'}) => bibleServer(role: role)
      ..reply(
        'GET $threads',
        Reply.ok(
          page([
            itemJson('Who wrote the second crossing?', opensAt: 3),
            itemJson(
              'The bell is cracked.',
              id: '99999999-9999-4999-8999-999999999992',
              resolvedAt: 7,
              position: 2,
            ),
          ]),
        ),
      )
      ..reply('GET $foreshadowing', Reply.ok(page([])))
      ..on('POST $threads', (o) => Reply(201, itemJson('x')))
      ..on('POST $threads/$item/resolve', (o) => Reply.ok(itemJson('x')))
      ..on('DELETE $threads/$item', (o) => const Reply(204))
      ..on('POST $foreshadowing', (o) => Reply(201, itemJson('x')));

    Future<FakeServer> open(WidgetTester tester, [FakeServer? server]) async {
      final fake = server ?? storyServer();
      await openBible(tester, fake);
      await tapText(tester, 'Plot threads');
      return fake;
    }

    testWidgets('shows the open ones first, and the rest on request', (
      tester,
    ) async {
      await open(tester);
      expect(find.text('Who wrote the second crossing?'), findsOneWidget);
      expect(find.text('Opened in scene 3'), findsOneWidget);
      expect(find.text('The bell is cracked.'), findsNothing);
      await tapText(tester, 'Resolved');
      expect(find.text('The bell is cracked.'), findsOneWidget);
      expect(find.text('From the start'), findsOneWidget);
      expect(find.text('Resolved in scene 7'), findsOneWidget);
      expect(find.text('Who wrote the second crossing?'), findsNothing);
      await tapText(tester, 'All');
      expect(find.text('Who wrote the second crossing?'), findsOneWidget);
      expect(find.text('The bell is cracked.'), findsOneWidget);
    });

    testWidgets('one is added from the start or from a scene', (tester) async {
      final server = await open(tester);
      await tapText(tester, 'Add');
      await tester.enterText(field(0), 'A ledger page is missing.');
      await tapText(tester, 'Save changes');
      await tapText(tester, 'Add');
      await tester.enterText(field(0), 'The tide is early.');
      await tester.enterText(field(1), '4');
      await tapText(tester, 'Save changes');
      final posts = [
        for (final r in server.requests)
          if (r.method == 'POST') r.data as Map,
      ];
      expect(posts[0]['text'], 'A ledger page is missing.');
      expect(posts[0]['opens_at'], 0);
      expect(posts[1]['opens_at'], 4);
    });

    testWidgets('an empty text or a bad scene is not sent', (tester) async {
      final server = await open(tester);
      await tapText(tester, 'Add');
      await tester.enterText(field(1), '0');
      await tapText(tester, 'Save changes');
      expect(find.text('This is required.'), findsOneWidget);
      expect(find.text('Enter a scene number of 1 or more.'), findsOneWidget);
      expect(sent(server), isEmpty);
    });

    testWidgets('is resolved only after the scene that opened it', (
      tester,
    ) async {
      final server = await open(tester);
      await tapText(tester, 'Resolve');
      await tester.enterText(field(0), '3');
      await tester.pumpAndSettle();
      expect(find.text('Enter a scene number of 4 or more.'), findsOneWidget);
      await tapText(tester, 'Resolve');
      expect(sent(server), isEmpty);
      await tester.enterText(field(0), '9');
      await tester.pumpAndSettle();
      await tapText(tester, 'Resolve');
      final post = server.requests.singleWhere((r) => r.method == 'POST');
      expect(post.path, '$threads/$item/resolve');
      expect((post.data as Map)['at'], 9);
    });

    testWidgets('deleting asks first', (tester) async {
      final server = await open(tester);
      await tapText(tester, 'Delete');
      expect(find.text('Delete this entry?'), findsOneWidget);
      await tapText(tester, 'Cancel');
      expect(sent(server), isEmpty);
      await tapText(tester, 'Delete');
      await tapText(tester, 'Delete');
      expect(sent(server), ['DELETE $threads/$item']);
    });

    testWidgets('foreshadowing has its own list and requests', (tester) async {
      final server = await open(tester);
      await tapText(tester, 'Foreshadowing');
      expect(find.text('Nothing here yet.'), findsOneWidget);
      await tapText(tester, 'Add');
      await tester.enterText(field(0), 'A key in the sand.');
      await tapText(tester, 'Save changes');
      expect(sent(server), ['POST $foreshadowing']);
    });

    testWidgets('a viewer reads and cannot change them', (tester) async {
      await open(tester, storyServer(role: 'viewer'));
      expect(find.text('Who wrote the second crossing?'), findsOneWidget);
      expect(find.text('Add'), findsNothing);
      expect(find.text('Resolve'), findsNothing);
      expect(find.text('Delete'), findsNothing);
    });
  });

  test('other names are one per line without blanks', () {
    expect(aliasLines(' a \n\n  \nb'), ['a', 'b']);
    expect(aliasLines('  '), isEmpty);
  });
}
