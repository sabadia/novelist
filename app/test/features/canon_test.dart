import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/features/canon/canon_repository.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show ShadOption, ShadSwitch;

import '../support/app_harness.dart';
import '../support/fake_server.dart';
import '../support/novel_fixtures.dart';

const signedIn = {
  'servers.profiles':
      '[{"id":"p1","name":"Home","url":"http://localhost:8000"}]',
  'servers.active': 'p1',
};

const canonPath = '/v1/novels/$novelId/canon';
const mira = '88888888-8888-4888-8888-888888888881';
const quay = '88888888-8888-4888-8888-888888888882';
const fact1 = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1';
const fact2 = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa2';

Map<String, Object?> assertionJson({
  String id = fact1,
  String predicate = 'located_at',
  String? objectName = 'Old Quay',
  String? objectValue,
  String kind = 'fact',
  String status = 'active',
  String origin = 'extracted',
  int from = 1,
  int? to,
  List<String>? knownTo,
  List<Map<String, Object?>> evidence = const [],
  int position = 1,
}) => {
  'id': id,
  'subject': mira,
  'subject_name': 'Mira',
  'predicate': predicate,
  'object_entity': objectName == null ? null : quay,
  'object_name': objectName,
  'object_value': objectValue,
  'kind': kind,
  'status': status,
  'origin': origin,
  'valid_from': from,
  'valid_to': to,
  'story_time': null,
  'known_to': knownTo,
  'evidence': evidence,
  'position': position,
};

Map<String, Object?> entry(String id, String kind, String name) => {
  'id': id,
  'novel_id': novelId,
  'kind': kind,
  'name': name,
  'aliases': <String>[],
  'description': '',
  'version': 1,
};

FakeServer canonServer({
  String role = 'owner',
  List<Map<String, Object?>>? facts,
  int? nextAfter,
}) {
  final first =
      facts ??
      [
        assertionJson(),
        assertionJson(
          id: fact2,
          predicate: 'injury',
          objectName: null,
          objectValue: 'right hand',
          kind: 'rule',
          status: 'stale',
          origin: 'author',
          from: 0,
          to: 4,
          knownTo: [mira],
          position: 2,
        ),
      ];
  return novelServer(
      role: role,
      grants: role == 'owner' ? const {} : {novelId: role},
    )
    ..reply(
      'GET /v1/novels/$novelId/entities',
      Reply.ok(
        page([
          entry(mira, 'character', 'Mira'),
          entry(quay, 'location', 'Old Quay'),
        ]),
      ),
    )
    ..on('GET $canonPath', (o) {
      if (o.queryParameters['after'] != null) {
        return Reply.ok({
          'items': [assertionJson(id: fact2, predicate: 'holds', position: 9)],
          'next_after': null,
        });
      }
      return Reply.ok({'items': first, 'next_after': nextAfter});
    })
    ..reply(
      'GET $canonPath/$fact1',
      Reply.ok(
        assertionJson(
          evidence: [
            {
              'revision_id': '44444444-4444-4444-8444-444444444440',
              'start': 0,
              'end': 11,
              'scene_id': sceneId(0),
              'scene_ordinal': 1,
              'quote': 'মিরা বন্দরে',
            },
          ],
        ),
      ),
    )
    ..on('POST $canonPath', (o) => Reply(201, assertionJson()))
    ..on('POST $canonPath/$fact1/close', (o) => Reply.ok(assertionJson(to: 5)))
    ..on('DELETE $canonPath/$fact1', (o) => const Reply(204));
}

Future<void> openCanon(WidgetTester tester, FakeServer server) async {
  await pumpApp(
    tester,
    server: server,
    prefs: signedIn,
    tokens: const {'p1': 'nvl_good'},
    size: const Size(1300, 2200),
  );
  await tester.tap(find.text('The Lighthouse').first);
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Canon'));
  await tester.tap(find.text('Canon'));
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label).last);
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Future<void> pick(WidgetTester tester, String key, String option) async {
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pumpAndSettle();
  // The option itself: the same words may also be on a fact behind it.
  await tester.tap(find.widgetWithText(ShadOption<String>, option));
  await tester.pumpAndSettle();
}

Iterable<Map<String, dynamic>> searches(FakeServer server) => [
  for (final r in server.requests)
    if (r.method == 'GET' && r.path == canonPath) r.queryParameters,
];

List<String> sent(FakeServer server) => [
  for (final r in server.requests)
    if (r.method != 'GET') '${r.method} ${r.path}',
];

/// The fields of the dialog that states a fact, in order.
Finder dialogField(int index) => find.byType(EditableText).at(index + 2);

void main() {
  group('searching', () {
    testWidgets('shows facts as sentences with what they are', (tester) async {
      await openCanon(tester, canonServer());
      expect(find.text('Mira located at Old Quay'), findsOneWidget);
      expect(find.text('Mira injury right hand'), findsOneWidget);
      expect(find.text('From scene 1'), findsOneWidget);
      expect(find.text('From the start, until scene 4'), findsOneWidget);
      expect(find.text('Known to: Mira'), findsOneWidget);
      expect(find.text('Needs checking'), findsOneWidget);
      expect(find.text('Read from the prose'), findsOneWidget);
      expect(find.text('Stated by the author'), findsOneWidget);
    });

    testWidgets('sends the filters chosen', (tester) async {
      final server = canonServer();
      await openCanon(tester, server);
      expect(searches(server).last['subject'], isNull);
      await pick(tester, 'filter-About', 'Old Quay');
      await pick(tester, 'filter-Kind', 'Rule');
      await pick(tester, 'filter-Status', 'Needs checking');
      await pick(tester, 'filter-Source', 'Stated by the author');
      await tester.enterText(find.byType(EditableText).at(0), 'hand');
      await tester.enterText(find.byType(EditableText).at(1), '3');
      await tapText(tester, 'Search');
      final query = searches(server).last;
      expect(query['subject'], quay);
      expect('${query['kind']}', 'rule');
      expect('${query['status']}', 'stale');
      expect('${query['origin']}', 'author');
      expect(query['text'], 'hand');
      expect(query['as_of'], 3);
    });

    testWidgets('typing alone does not search', (tester) async {
      final server = canonServer();
      await openCanon(tester, server);
      final before = searches(server).length;
      await tester.enterText(find.byType(EditableText).at(0), 'ha');
      await tester.pumpAndSettle();
      expect(searches(server), hasLength(before));
    });

    testWidgets('loads the next page after the last position', (tester) async {
      final server = canonServer(nextAfter: 2);
      await openCanon(tester, server);
      await tapText(tester, 'Load more');
      expect(searches(server).last['after'], 2);
      expect(find.text('Mira holds Old Quay'), findsOneWidget);
      expect(find.text('Mira located at Old Quay'), findsOneWidget);
      expect(find.text('Load more'), findsNothing);
    });

    testWidgets('nothing found says so', (tester) async {
      await openCanon(tester, canonServer(facts: []));
      expect(find.text('Nothing here yet.'), findsOneWidget);
    });
  });

  group('a fact', () {
    testWidgets('quotes the words it was read from and leads to them', (
      tester,
    ) async {
      final server = canonServer(facts: [assertionJson()]);
      await openCanon(tester, server);
      await tapText(tester, 'Details');
      expect(find.text('“মিরা বন্দরে”'), findsOneWidget);
      await tapText(tester, 'Scene 1');
      expect(find.byType(ShadSwitch), findsNothing);
      expect(find.text('Details'), findsNothing, reason: 'now in the reader');
    });

    testWidgets('is closed only after the scene it began', (tester) async {
      final server = canonServer(facts: [assertionJson(from: 3)]);
      await openCanon(tester, server);
      await tapText(tester, 'Stops holding…');
      await tester.enterText(find.byType(EditableText).last, '3');
      await tester.pumpAndSettle();
      expect(find.text('Enter a scene number of 4 or more.'), findsOneWidget);
      await tapText(tester, 'Save changes');
      expect(sent(server), isEmpty);
      await tester.enterText(find.byType(EditableText).last, '6');
      await tester.pumpAndSettle();
      await tapText(tester, 'Save changes');
      final post = server.requests.singleWhere((r) => r.method == 'POST');
      expect(post.path, '$canonPath/$fact1/close');
      expect((post.data as Map)['at'], 6);
    });

    testWidgets('is retracted only after asking', (tester) async {
      final server = canonServer(facts: [assertionJson()]);
      await openCanon(tester, server);
      await tapText(tester, 'Retract');
      expect(find.text('Retract this fact?'), findsOneWidget);
      await tapText(tester, 'Cancel');
      expect(sent(server), isEmpty);
      await tapText(tester, 'Retract');
      await tapText(tester, 'Retract');
      expect(sent(server), ['DELETE $canonPath/$fact1']);
    });

    testWidgets('a retracted one offers no change', (tester) async {
      await openCanon(
        tester,
        canonServer(facts: [assertionJson(status: 'retracted')]),
      );
      expect(find.text('Retracted'), findsOneWidget);
      expect(find.text('Retract'), findsNothing);
      expect(find.text('Stops holding…'), findsNothing);
    });

    testWidgets('a viewer reads and cannot change canon', (tester) async {
      await openCanon(tester, canonServer(role: 'viewer'));
      expect(find.text('Mira located at Old Quay'), findsOneWidget);
      expect(find.text('State a fact'), findsNothing);
      expect(find.text('Retract'), findsNothing);
    });
  });

  group('stating a fact', () {
    Future<FakeServer> open(WidgetTester tester) async {
      final server = canonServer();
      await openCanon(tester, server);
      await tapText(tester, 'State a fact');
      return server;
    }

    testWidgets('needs a subject, what is said and a value', (tester) async {
      final server = await open(tester);
      await tester.enterText(dialogField(0), 'Located At');
      await tapText(tester, 'Save changes');
      expect(find.textContaining('lower-case English letters'), findsOneWidget);
      expect(find.text('This is required.'), findsNWidgets(2));
      expect(sent(server), isEmpty);
    });

    testWidgets('sends a value with its range', (tester) async {
      final server = await open(tester);
      await pick(tester, 'fact-subject', 'Mira');
      await tester.enterText(dialogField(0), 'carries');
      await tester.enterText(dialogField(1), 'a brass key');
      await tester.enterText(dialogField(2), '2');
      await tester.enterText(dialogField(3), '5');
      await tapText(tester, 'Save changes');
      final body =
          server.requests.singleWhere((r) => r.method == 'POST').data as Map;
      expect(body['subject'], mira);
      expect(body['predicate'], 'carries');
      expect(body['object_value'], 'a brass key');
      expect(body['object_entity'], isNull);
      expect(body['kind'], 'fact');
      expect(body['valid_from'], 2);
      expect(body['valid_to'], 5);
      expect(body['known_to'], isNull, reason: 'everyone');
    });

    testWidgets('can point to an entry and be known to some', (tester) async {
      final server = await open(tester);
      await pick(tester, 'fact-subject', 'Mira');
      await tester.enterText(dialogField(0), 'located_at');
      await tapText(tester, 'Points to an entry');
      await pick(tester, 'fact-object', 'Old Quay');
      await pick(tester, 'fact-kind', 'Belief');
      await tester.tap(find.byType(ShadSwitch));
      await tester.pumpAndSettle();
      await tapText(tester, 'Save changes');
      expect(sent(server), isEmpty, reason: 'nobody chosen');
      await tester.tap(find.text('Mira').last);
      await tester.pumpAndSettle();
      await tapText(tester, 'Save changes');
      final body =
          server.requests.singleWhere((r) => r.method == 'POST').data as Map;
      expect(body['object_entity'], quay);
      expect(body['object_value'], isNull);
      expect(body['kind'], 'belief');
      expect(body['known_to'], [mira]);
    });

    testWidgets('an end must come after the start', (tester) async {
      await open(tester);
      await tester.enterText(dialogField(2), '4');
      await tester.enterText(dialogField(3), '4');
      await tester.pumpAndSettle();
      expect(find.text('Enter a scene number of 5 or more.'), findsOneWidget);
    });

    testWidgets('a refusal from the server is put in words', (tester) async {
      final server = canonServer()
        ..on(
          'POST $canonPath',
          (o) => Reply.problem(404, 'canon.unknown_entity'),
        );
      await openCanon(tester, server);
      await tapText(tester, 'State a fact');
      await pick(tester, 'fact-subject', 'Mira');
      await tester.enterText(dialogField(0), 'carries');
      await tester.enterText(dialogField(1), 'x');
      await tapText(tester, 'Save changes');
      expect(find.textContaining('no longer exists'), findsOneWidget);
    });
  });

  test('equal filters are the same search', () {
    expect(const CanonFilter(text: 'a'), const CanonFilter(text: 'a'));
    expect(
      const CanonFilter(text: 'a').hashCode,
      const CanonFilter(text: 'a').hashCode,
    );
    expect(const CanonFilter(asOf: 1), isNot(const CanonFilter(asOf: 2)));
  });
}
