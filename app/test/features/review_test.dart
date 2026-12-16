import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show ShadCheckbox, ShadSwitch;

import '../support/app_harness.dart';
import '../support/fake_server.dart';
import '../support/novel_fixtures.dart';

const signedIn = {
  'servers.profiles':
      '[{"id":"p1","name":"Home","url":"http://localhost:8000"}]',
  'servers.active': 'p1',
};

const impactPath = '/v1/novels/$novelId/impact';
const repairsPath = '/v1/novels/$novelId/repairs';
const repairId = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1';
const repairStart = 'POST /v1/novels/$novelId/jobs/repair';

Map<String, Object?> staleJson(int ordinal, {String? name = 'Mira'}) => {
  'scene_id': sceneId(ordinal),
  'chapter_id': chapterId,
  'ordinal': ordinal,
  'reasons': [
    {
      'kind': 'changed_fact',
      'entity_id': '88888888-8888-4888-8888-888888888881',
      'entity_name': name,
      'predicate': 'located_at',
    },
    {
      'kind': 'mentions_entity',
      'entity_id': '88888888-8888-4888-8888-888888888881',
      'entity_name': name,
      'predicate': null,
    },
  ],
  'caused_by': [
    {
      'scene_id': sceneId(0),
      'ordinal': 1,
      'revision_id': '44444444-4444-4444-8444-444444444440',
    },
  ],
};

Map<String, Object?> repairJson({
  String id = repairId,
  String status = 'proposed',
  int unresolved = 0,
  int ordinal = 2,
}) => {
  'id': id,
  'scene_id': sceneId(2),
  'scene_ordinal': ordinal,
  'status': status,
  'base_revision_id': '44444444-4444-4444-8444-444444444442',
  'words': 120,
  'unresolved': unresolved,
  'published_revision_id': null,
  'created_at': '2026-12-16T10:00:00Z',
  'decided_at': null,
};

Map<String, Object?> detailJson({String status = 'proposed'}) =>
    repairJson(status: status)..addAll({
      'text': 'The whole new scene.',
      'words_added': 3,
      'words_removed': 2,
      'changes': [
        {
          'op': 'replace',
          'before': ['The old line.'],
          'after': ['The new line.'],
        },
      ],
    });

FakeServer reviewServer({
  String role = 'owner',
  List<Map<String, Object?>>? stale,
  List<Map<String, Object?>>? repairs,
}) {
  final scenes = stale ?? [staleJson(2), staleJson(3, name: null)];
  return novelServer(
      role: role,
      grants: role == 'owner' ? const {} : {novelId: role},
    )
    ..reply('GET /v1/info', Reply.ok(FakeServer.infoJson()))
    ..on(
      'GET $impactPath',
      (o) => Reply.ok({
        'scenes': scenes,
        'chapters_with_stale_summaries': <String>[],
      }),
    )
    ..on('DELETE $impactPath/${sceneId(2)}', (o) {
      scenes.removeAt(0);
      return const Reply(204);
    })
    ..reply('GET $repairsPath', Reply.ok(page(repairs ?? [repairJson()])))
    ..reply('GET $repairsPath/$repairId', Reply.ok(detailJson()))
    ..on(
      'POST $repairsPath/$repairId/approve',
      (o) => Reply.ok(repairJson(status: 'approved')),
    )
    ..on(
      'POST $repairsPath/$repairId/reject',
      (o) => Reply.ok(repairJson(status: 'rejected')),
    )
    ..on(repairStart, (o) => Reply(202, jobJson('queued', kind: 'repair')))
    ..reply('GET /v1/jobs/$jobId', Reply.ok(jobJson('queued', kind: 'repair')));
}

Future<void> openReview(WidgetTester tester, FakeServer server) async {
  await pumpApp(
    tester,
    server: server,
    prefs: signedIn,
    tokens: const {'p1': 'nvl_good'},
    size: const Size(1400, 2200),
  );
  await tester.tap(find.text('The Lighthouse').first);
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Review'));
  await tester.tap(find.text('Review'));
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label).last);
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

List<String> sent(FakeServer server) => [
  for (final r in server.requests)
    if (r.method != 'GET') '${r.method} ${r.path}',
];

void main() {
  group('scenes to review', () {
    testWidgets('are listed with why and what caused it', (tester) async {
      await openReview(tester, reviewServer());
      expect(find.text('Scene 2'), findsWidgets);
      expect(find.text('Scene 3'), findsOneWidget);
      expect(find.text('Mira: “located at” changed'), findsOneWidget);
      expect(find.text('Mentions Mira, who changed'), findsOneWidget);
      expect(
        find.text('a removed entry: “located at” changed'),
        findsOneWidget,
      );
      expect(find.text('Caused by the edit of scene 1'), findsNWidgets(2));
    });

    testWidgets('all are chosen for repair unless unticked', (tester) async {
      final server = reviewServer();
      await openReview(tester, server);
      expect(find.text('Propose repairs for 2 scenes'), findsOneWidget);
      await tester.tap(find.byType(ShadCheckbox).first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).last, '2');
      await tester.pumpAndSettle();
      await tapText(tester, 'Propose a repair for 1 scene');
      final post = server.requests.singleWhere((r) => r.method == 'POST');
      final body = post.data as Map;
      expect(body['scene_ids'], [sceneId(3)]);
      expect(body['budget_usd'], '2');
      expect('${post.headers['Idempotency-Key']}', matches(r'^[0-9a-f]{32}$'));
      expect(find.text('Repair job'), findsOneWidget);
    });

    testWidgets('with none chosen nothing can be proposed', (tester) async {
      final server = reviewServer();
      await openReview(tester, server);
      await tester.tap(find.byType(ShadCheckbox).at(0));
      await tester.tap(find.byType(ShadCheckbox).at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Propose repairs for 0'));
      await tester.pumpAndSettle();
      expect(sent(server), isEmpty);
    });

    testWidgets('one can be dismissed as fine', (tester) async {
      final server = reviewServer();
      await openReview(tester, server);
      await tester.tap(find.text('It is fine as it is').first);
      await tester.pumpAndSettle();
      expect(sent(server), ['DELETE $impactPath/${sceneId(2)}']);
      expect(find.text('Propose a repair for 1 scene'), findsOneWidget);
    });

    testWidgets('nothing stale says so', (tester) async {
      await openReview(tester, reviewServer(stale: []));
      expect(find.text('Nothing needs review.'), findsOneWidget);
    });

    testWidgets('a viewer sees them but changes nothing', (tester) async {
      await openReview(tester, reviewServer(role: 'viewer'));
      expect(find.text('Scene 3'), findsOneWidget);
      expect(find.byType(ShadCheckbox), findsNothing);
      expect(find.text('It is fine as it is'), findsNothing);
      expect(find.textContaining('Propose repairs for'), findsNothing);
      expect(find.textContaining('A job writes a proposed'), findsNothing);
    });
  });

  group('proposed repairs', () {
    testWidgets('are listed, and the decided ones on request', (tester) async {
      final server = reviewServer(repairs: [repairJson(unresolved: 2)]);
      await openReview(tester, server);
      expect(find.text('2 problems still seen'), findsOneWidget);
      var queries = [
        for (final r in server.requests)
          if (r.path == repairsPath) '${r.queryParameters['status']}',
      ];
      expect(queries.last, 'proposed');
      await tester.tap(find.byType(ShadSwitch));
      await tester.pumpAndSettle();
      queries = [
        for (final r in server.requests)
          if (r.path == repairsPath) '${r.queryParameters['status']}',
      ];
      expect(queries.last, 'null');
    });

    testWidgets('show the changes, or the whole text', (tester) async {
      await openReview(tester, reviewServer());
      await tapText(tester, 'Review');
      expect(find.text('3 words added, 2 words removed'), findsOneWidget);
      expect(find.text('The old line.'), findsOneWidget);
      expect(find.text('The new line.'), findsOneWidget);
      await tapText(tester, 'Show the whole proposed text');
      expect(find.text('The whole new scene.'), findsOneWidget);
      expect(find.text('The old line.'), findsNothing);
    });

    testWidgets('one is published', (tester) async {
      final server = reviewServer();
      await openReview(tester, server);
      await tapText(tester, 'Review');
      await tapText(tester, 'Publish this version');
      expect(sent(server), ['POST $repairsPath/$repairId/approve']);
      expect(find.text('Publish this version'), findsNothing, reason: 'closed');
    });

    testWidgets('one is rejected', (tester) async {
      final server = reviewServer();
      await openReview(tester, server);
      await tapText(tester, 'Review');
      await tapText(tester, 'Reject');
      expect(sent(server), ['POST $repairsPath/$repairId/reject']);
    });

    testWidgets('a repair the scene moved past is explained', (tester) async {
      final server = reviewServer()
        ..on(
          'POST $repairsPath/$repairId/approve',
          (o) => Reply.problem(409, 'repair.stale_base'),
        );
      await openReview(tester, server);
      await tapText(tester, 'Review');
      await tapText(tester, 'Publish this version');
      expect(find.textContaining('cannot be published'), findsOneWidget);
    });

    testWidgets('a viewer reads a proposal and cannot decide it', (
      tester,
    ) async {
      await openReview(tester, reviewServer(role: 'viewer'));
      await tapText(tester, 'Review');
      expect(find.text('The new line.'), findsOneWidget);
      expect(find.text('Publish this version'), findsNothing);
      expect(find.text('Reject'), findsNothing);
    });
  });
}
