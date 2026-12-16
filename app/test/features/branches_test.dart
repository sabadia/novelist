import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/core/branch.dart';
import 'package:shadcn_ui/shadcn_ui.dart'
    show ShadButton, ShadDialog, ShadOption;

import '../support/app_harness.dart';
import '../support/fake_server.dart';
import '../support/novel_fixtures.dart';

const signedIn = {
  'servers.profiles':
      '[{"id":"p1","name":"Home","url":"http://localhost:8000"}]',
  'servers.active': 'p1',
};

const branchesPath = '/v1/novels/$novelId/branches';
const outlinePath = '/v1/novels/$novelId/outline';

Map<String, Object?> branchJson(
  String name, {
  String? parent,
  int? forkedAt,
  int scenes = 2,
}) => {
  'id': 'id-$name',
  'name': name,
  'parent': parent,
  'forked_at_scene': forkedAt,
  'scenes_with_prose': scenes,
  'created_at': null,
};

FakeServer branchServer({String role = 'owner', bool forked = true}) {
  final textPath = '/v1/novels/$novelId/scenes/${sceneId(0)}/text';
  return novelServer(
      role: role,
      grants: role == 'owner' ? const {} : {novelId: role},
    )
    ..reply(
      'GET $branchesPath',
      Reply.ok({
        'items': [
          branchJson('main'),
          if (forked) branchJson('alt', parent: 'main', forkedAt: 1),
        ],
      }),
    )
    ..on(
      'POST $branchesPath',
      (o) => Reply(201, branchJson('dark-ending', parent: 'main')),
    )
    ..on('GET $textPath', (o) {
      final branch = o.queryParameters['branch'];
      return Reply.ok(
        revisionJson(
          0,
          text: branch == 'alt' ? 'The light failed.' : 'The light held.',
        ),
      );
    });
}

Future<ProviderContainer> openBranches(
  WidgetTester tester,
  FakeServer server,
) async {
  final container = await pumpApp(
    tester,
    server: server,
    prefs: signedIn,
    tokens: const {'p1': 'nvl_good'},
    size: const Size(1500, 2000),
  );
  await tester.tap(find.text('The Lighthouse').first);
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Branches'));
  await tester.tap(find.text('Branches'));
  await tester.pumpAndSettle();
  return container;
}

Future<void> tapText(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label).last);
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Future<void> pick(WidgetTester tester, String key, String option) async {
  await tester.ensureVisible(find.byKey(ValueKey(key)));
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(ShadOption<String>, option));
  await tester.pumpAndSettle();
}

/// A field of the dialog; the page behind has fields of its own.
Finder dialogField(int index) => find
    .descendant(
      of: find.byType(ShadDialog),
      matching: find.byType(EditableText),
    )
    .at(index);

/// The fork button of the dialog (its title says the same words).
Future<void> confirmFork(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(ShadDialog),
      matching: find.widgetWithText(ShadButton, 'New branch'),
    ),
  );
  await tester.pumpAndSettle();
}

/// Whether the API lets a GET of [path] name a branch.
bool takesBranch(String path) {
  final spec = jsonDecode(
    File('../openapi/openapi.json').readAsStringSync(),
  ) as Map<String, Object?>;
  for (final entry in (spec['paths']! as Map<String, Object?>).entries) {
    final get = (entry.value! as Map<String, Object?>)['get'];
    if (get is! Map) continue;
    final parameters = get['parameters'] as List<Object?>? ?? const [];
    if (!parameters.any((p) => (p! as Map)['name'] == 'branch')) continue;
    final pattern = entry.key.replaceAll(RegExp(r'\{[a-z_]+\}'), '[^/]+');
    if (RegExp('^$pattern\$').hasMatch(path)) return true;
  }
  return false;
}

List<String> sent(FakeServer server) => [
  for (final r in server.requests)
    if (r.method != 'GET') '${r.method} ${r.path}',
];

void main() {
  testWidgets('lists the branches and where each came from', (tester) async {
    await openBranches(tester, branchServer());
    expect(find.text('main line'), findsWidgets);
    expect(find.text('alt'), findsWidgets);
    expect(
      find.text('Forked from main. Shares the scenes up to 1'),
      findsOneWidget,
    );
    expect(find.text('Working here'), findsOneWidget);
  });

  testWidgets('switching is shown and followed by later reads', (tester) async {
    final server = branchServer();
    final container = await openBranches(tester, server);
    await tapText(tester, 'Work on this');
    expect(container.read(selectedBranchesProvider), {novelId: 'alt'});
    expect(find.text('You are working on the branch “alt”.'), findsOneWidget);
    await tester.ensureVisible(find.text('Outline'));
    await tester.tap(find.text('Outline'));
    await tester.pumpAndSettle();
    final outline = server.requests.lastWhere((r) => r.path == outlinePath);
    expect(outline.queryParameters['branch'], 'alt');

    await tapText(tester, 'Back to the main line');
    expect(container.read(selectedBranchesProvider), isEmpty);
    final again = server.requests.lastWhere((r) => r.path == outlinePath);
    expect(again.queryParameters['branch'], isNull);
  });

  testWidgets('every section reads the branch that was switched to', (
    tester,
  ) async {
    final server = branchServer();
    await openBranches(tester, server);
    await tapText(tester, 'Work on this');
    final before = server.requests.length;
    for (final section in ['Outline', 'Read', 'Write', 'Canon', 'Review']) {
      await tester.ensureVisible(find.text(section).first);
      await tester.tap(find.text(section).first);
      await tester.pumpAndSettle();
    }
    final reads = [
      for (final r in server.requests.skip(before))
        if (r.method == 'GET' && takesBranch(r.path)) r,
    ];
    expect(reads.map((r) => r.path), contains(outlinePath));
    expect(reads.length, greaterThan(3), reason: 'the sections asked');
    expect([
      for (final r in reads)
        if (r.queryParameters['branch'] != 'alt') r.path,
    ], isEmpty);
  });

  testWidgets('a new branch is forked and worked on', (tester) async {
    final server = branchServer();
    final container = await openBranches(tester, server);
    await tapText(tester, 'New branch');
    await tester.enterText(dialogField(0), 'dark-ending');
    await tester.enterText(dialogField(1), '3');
    await confirmFork(tester);
    final post = server.requests.singleWhere((r) => r.method == 'POST');
    final body = post.data as Map;
    expect(body['name'], 'dark-ending');
    expect(body['from_branch'], isNull, reason: 'main is the default');
    expect(body['at_scene'], 3);
    expect(container.read(selectedBranchesProvider), {novelId: 'dark-ending'});
  });

  testWidgets('a bad name or scene is not sent', (tester) async {
    final server = branchServer();
    await openBranches(tester, server);
    await tapText(tester, 'New branch');
    await tester.enterText(dialogField(0), '-no');
    await tester.enterText(dialogField(1), 'x');
    await tester.pumpAndSettle();
    expect(find.textContaining('Start with a letter'), findsOneWidget);
    await confirmFork(tester);
    expect(sent(server), isEmpty);
  });

  testWidgets('a taken name is said', (tester) async {
    final server = branchServer()
      ..on(
        'POST $branchesPath',
        (o) => Reply.problem(409, 'branch.name_taken'),
      );
    await openBranches(tester, server);
    await tapText(tester, 'New branch');
    await tester.enterText(dialogField(0), 'alt');
    await confirmFork(tester);
    expect(find.textContaining('already exists'), findsOneWidget);
  });

  testWidgets('compares a scene across two branches', (tester) async {
    await openBranches(tester, branchServer());
    await tester.enterText(find.byType(EditableText).last, '1');
    await tapText(tester, 'Compare');
    expect(find.text('The light held.'), findsOneWidget);
    expect(find.text('The light failed.'), findsOneWidget);
  });

  testWidgets('the same text on both is said, and a missing scene', (
    tester,
  ) async {
    await openBranches(tester, branchServer());
    await pick(tester, 'compare-right', 'main line');
    await tester.enterText(find.byType(EditableText).last, '1');
    await tapText(tester, 'Compare');
    expect(find.text('Both say the same.'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).last, '99');
    await tapText(tester, 'Compare');
    expect(find.text('There is no scene with that number.'), findsOneWidget);
  });

  testWidgets('a scene one side has not written compares as all added', (
    tester,
  ) async {
    final textPath = '/v1/novels/$novelId/scenes/${sceneId(0)}/text';
    final server = branchServer()
      ..on(
        'GET $textPath',
        (o) => o.queryParameters['branch'] == 'alt'
            ? Reply.ok(revisionJson(0, text: 'The light failed.'))
            : Reply.problem(404, 'manuscript.no_prose'),
      );
    await openBranches(tester, server);
    await tester.enterText(find.byType(EditableText).last, '1');
    await tapText(tester, 'Compare');
    expect(find.text('3 words added, 0 words removed'), findsOneWidget);
    expect(find.text('The light failed.'), findsOneWidget);
  });

  testWidgets('with one branch there is nothing to compare', (tester) async {
    await openBranches(tester, branchServer(forked: false));
    expect(find.text('Compare a scene across branches'), findsNothing);
  });

  testWidgets('a viewer can switch but not fork', (tester) async {
    await openBranches(tester, branchServer(role: 'viewer'));
    expect(find.text('New branch'), findsNothing);
    expect(find.text('Work on this'), findsOneWidget);
  });

  test('a branch belongs to one novel, and main clears it', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(selectedBranchesProvider.notifier);
    notifier.select('a', 'alt');
    notifier.select('b', 'other');
    expect(container.read(selectedBranchesProvider), {
      'a': 'alt',
      'b': 'other',
    });
    notifier.select('a', 'main');
    notifier.select('b', null);
    expect(container.read(selectedBranchesProvider), isEmpty);
  });
}
