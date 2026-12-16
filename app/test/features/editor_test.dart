import 'package:dio/dio.dart' show RequestOptions;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderContainer;
import 'package:novelist_app/core/preferences.dart';
import 'package:novelist_app/features/manuscript/drafts.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show LucideIcons, ShadButton;

import '../support/app_harness.dart';
import '../support/fake_server.dart';
import '../support/novel_fixtures.dart';

const signedIn = {
  'servers.profiles':
      '[{"id":"p1","name":"Home","url":"http://localhost:8000"}]',
  'servers.active': 'p1',
};

String textPath(int scene) =>
    'GET /v1/novels/$novelId/scenes/${sceneId(scene)}/text';
String putPath(int scene) =>
    'PUT /v1/novels/$novelId/scenes/${sceneId(scene)}/text';
String revisionsPath(int scene) =>
    'GET /v1/novels/$novelId/scenes/${sceneId(scene)}/revisions';

FakeServer editorServer({String role = 'owner'}) {
  final outline = {
    'chapters': [
      chapterJson(
        ordinal: 0,
        title: 'Arrival',
        scenes: [sceneJson(0), sceneJson(1), sceneJson(2, written: false)],
      ),
    ],
  };
  return novelServer(role: role, outline: outline)
    ..reply(
      textPath(0),
      Reply.ok(revisionJson(0, text: 'Alpha one.\n\nAlpha two.', words: 4)),
    )
    ..reply(
      textPath(1),
      Reply.ok(revisionJson(1, text: 'Beta text.', words: 2)),
    )
    ..reply(textPath(2), Reply.problem(404, 'manuscript.no_prose'))
    ..reply(
      revisionsPath(0),
      Reply.ok(
        page([
          revisionInfoJson(0, 0, author: 'model', words: 3),
          revisionInfoJson(
            0,
            1,
            parent: revisionId(0, 0),
            author: 'human',
            head: true,
            words: 4,
          ),
        ]),
      ),
    );
}

Future<ProviderContainer> openWrite(
  WidgetTester tester,
  FakeServer server, {
  int scene = 0,
  Size size = const Size(1500, 1400),
}) async {
  final container = await pumpApp(
    tester,
    server: server,
    prefs: signedIn,
    tokens: const {'p1': 'nvl_good'},
    size: size,
  );
  await tester.tap(find.text('The Lighthouse').first);
  await tester.pumpAndSettle();
  // On a narrow window the section row has to be scrolled to reach it.
  await tester.ensureVisible(find.text('Write').first);
  await tester.tap(find.text('Write').first);
  await tester.pumpAndSettle();
  await pickScene(tester, scene);
  return container;
}

Future<void> pickScene(WidgetTester tester, int scene) async {
  await tester.tap(find.byIcon(LucideIcons.chevronsUpDown));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Scene ${scene + 1}').last);
  await tester.pumpAndSettle();
}

Finder editorField() => find.byType(EditableText).first;

String editorText(WidgetTester tester) =>
    tester.widget<EditableText>(editorField()).controller.text;

Future<void> type(WidgetTester tester, String text) async {
  await tester.enterText(editorField(), text);
  await tester.pump();
}

Future<void> tapText(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label).first);
  await tester.tap(find.text(label).first);
  await tester.pumpAndSettle();
}

RequestOptions lastPut(FakeServer server) =>
    server.requests.lastWhere((r) => r.method == 'PUT');

void main() {
  group('opening a scene', () {
    testWidgets('shows its prose, brief and counts', (tester) async {
      await openWrite(tester, editorServer());
      expect(editorText(tester), 'Alpha one.\n\nAlpha two.');
      expect(find.text('Brief: brief 0'), findsOneWidget);
      expect(find.text('4 words · 22 characters'), findsOneWidget);
      expect(find.text('Chapter 1 · Scene 1'), findsOneWidget);
    });

    testWidgets(
      'a scene with no prose says the first save is its first revision',
      (tester) async {
        await openWrite(tester, editorServer(), scene: 2);
        expect(editorText(tester), '');
        expect(
          find.textContaining('Nothing is written for this scene yet'),
          findsOneWidget,
        );
      },
    );

    testWidgets('nothing chosen asks for a scene', (tester) async {
      final container = await pumpApp(
        tester,
        server: editorServer(),
        prefs: signedIn,
        tokens: const {'p1': 'nvl_good'},
        size: const Size(1200, 1400),
      );
      expect(container, isNotNull);
      await tester.tap(find.text('The Lighthouse').first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Write').first);
      await tester.tap(find.text('Write').first);
      await tester.pumpAndSettle();
      expect(find.text('Choose a scene to write'), findsWidgets);
    });

    testWidgets('a novel with no scenes points to the outline', (tester) async {
      final server = novelServer(outline: {'chapters': <Object?>[]});
      await pumpApp(
        tester,
        server: server,
        prefs: signedIn,
        tokens: const {'p1': 'nvl_good'},
        size: const Size(1200, 1400),
      );
      await tester.tap(find.text('The Lighthouse').first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Write').first);
      await tester.tap(find.text('Write').first);
      await tester.pumpAndSettle();
      expect(
        find.text('Add a chapter and a scene in the outline first.'),
        findsOneWidget,
      );
    });

    testWidgets('a viewer reads and cannot save', (tester) async {
      await openWrite(tester, editorServer(role: 'viewer'));
      expect(
        find.text('You can read this scene but not change it.'),
        findsOneWidget,
      );
      expect(find.text('Save revision'), findsNothing);
    });
  });

  group('saving', () {
    testWidgets('sends the text with the revision it was based on', (
      tester,
    ) async {
      final server = editorServer()
        ..on(
          putPath(0),
          (o) => Reply.ok(revisionJson(0, text: 'New text here.', words: 3)),
        );
      await openWrite(tester, server);
      await type(tester, 'New text here.');
      expect(find.text('Unsaved changes'), findsOneWidget);
      await tapText(tester, 'Save revision');
      final put = lastPut(server);
      expect(put.headers['If-Match'], '"${revisionJson(0)['id']}"');
      expect((put.data as Map)['text'], 'New text here.');
      expect(find.text('Saved as a new revision (3 words).'), findsOneWidget);
      expect(find.text('Unsaved changes'), findsNothing);
    });

    testWidgets('the first save of an unwritten scene is based on none', (
      tester,
    ) async {
      final server = editorServer()
        ..on(
          putPath(2),
          (o) => Reply.ok(revisionJson(2, text: 'First.', words: 1)),
        );
      await openWrite(tester, server, scene: 2);
      await type(tester, 'First.');
      await tapText(tester, 'Save revision');
      expect(lastPut(server).headers['If-Match'], '"none"');
    });

    testWidgets('two saves in a row build on each other', (tester) async {
      var n = 0;
      final server = editorServer()
        ..on(putPath(0), (o) {
          n++;
          return Reply.ok({
            ...revisionJson(0, text: 'v$n', words: 1),
            'id': '44444444-4444-4444-8444-44444444440$n',
          });
        });
      await openWrite(tester, server);
      await type(tester, 'v1');
      await tapText(tester, 'Save revision');
      await type(tester, 'v2');
      await tapText(tester, 'Save revision');
      final puts = server.requests.where((r) => r.method == 'PUT').toList();
      expect(puts, hasLength(2));
      expect(
        puts[1].headers['If-Match'],
        '"44444444-4444-4444-8444-444444444401"',
      );
    });

    testWidgets('an empty text is refused before anything is sent', (
      tester,
    ) async {
      final server = editorServer();
      await openWrite(tester, server);
      await type(tester, '   ');
      await tapText(tester, 'Save revision');
      expect(find.text('The text cannot be empty.'), findsOneWidget);
      expect(server.requests.where((r) => r.method == 'PUT'), isEmpty);
    });

    testWidgets('a text over the limit is refused with the numbers', (
      tester,
    ) async {
      final server = editorServer();
      await openWrite(tester, server);
      await type(tester, 'x' * 200001);
      await tapText(tester, 'Save revision');
      expect(find.textContaining('200001 of at most 200000'), findsOneWidget);
      expect(server.requests.where((r) => r.method == 'PUT'), isEmpty);
    });

    testWidgets('saving with no change says so and sends nothing', (
      tester,
    ) async {
      final server = editorServer();
      await openWrite(tester, server);
      await tapText(tester, 'Save revision');
      expect(find.text('No changes to save.'), findsOneWidget);
      expect(server.requests.where((r) => r.method == 'PUT'), isEmpty);
    });

    testWidgets('Ctrl+S saves', (tester) async {
      final server = editorServer()
        ..on(
          putPath(0),
          (o) => Reply.ok(revisionJson(0, text: 'Quick.', words: 1)),
        );
      await openWrite(tester, server);
      await type(tester, 'Quick.');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(server.requests.where((r) => r.method == 'PUT'), hasLength(1));
    });

    testWidgets('a server error is shown and the text stays', (tester) async {
      final server = editorServer()
        ..on(putPath(0), (o) => Reply.problem(500, 'internal.error'));
      await openWrite(tester, server);
      await type(tester, 'Keep me.');
      await tapText(tester, 'Save revision');
      expect(find.textContaining('The server had a problem'), findsOneWidget);
      expect(editorText(tester), 'Keep me.');
      expect(find.text('Unsaved changes'), findsOneWidget);
    });
  });

  group('when someone else changed the scene', () {
    const theirs = '44444444-4444-4444-8444-444444444499';

    /// The scene is first read as its original head; after a refused save the
    /// server has moved on to someone else's revision.
    FakeServer conflictServer() {
      var puts = 0;
      return editorServer()
        ..on(textPath(0), (o) {
          if (puts == 0) {
            return Reply.ok(
              revisionJson(0, text: 'Alpha one.\n\nAlpha two.', words: 4),
            );
          }
          return Reply.ok({
            ...revisionJson(0, text: 'Their text.', words: 2),
            'id': theirs,
          });
        })
        ..on(putPath(0), (o) {
          puts++;
          if (puts == 1) {
            return Reply.problem(
              412,
              'manuscript.stale_revision',
              more: {'current_revision': theirs},
            );
          }
          return Reply.ok({
            ...revisionJson(0, text: 'Mine.', words: 1),
            'id': '44444444-4444-4444-8444-444444444498',
          });
        });
    }

    Future<FakeServer> refused(WidgetTester tester) async {
      final server = conflictServer();
      await openWrite(tester, server);
      await type(tester, 'Mine.');
      await tapText(tester, 'Save revision');
      return server;
    }

    testWidgets('a refused save shows the difference and three ways out', (
      tester,
    ) async {
      await refused(tester);
      expect(find.text('Someone changed this scene'), findsOneWidget);
      expect(find.text('Keep mine'), findsOneWidget);
      expect(find.text('Take theirs'), findsOneWidget);
      expect(find.text('Keep editing'), findsOneWidget);
      expect(find.text('Removed'), findsOneWidget);
      expect(find.text('Added'), findsOneWidget);
      expect(find.text('Their text.'), findsWidgets);
    });

    testWidgets('keep mine saves on top of theirs', (tester) async {
      final server = await refused(tester);
      await tapText(tester, 'Keep mine');
      final puts = server.requests.where((r) => r.method == 'PUT').toList();
      expect(puts, hasLength(2));
      expect(puts[0].headers['If-Match'], '"${revisionJson(0)['id']}"');
      expect(puts[1].headers['If-Match'], '"$theirs"');
      expect((puts[1].data as Map)['text'], 'Mine.');
      expect(find.textContaining('Saved as a new revision'), findsOneWidget);
    });

    testWidgets('take theirs replaces what was typed', (tester) async {
      final server = await refused(tester);
      await tapText(tester, 'Take theirs');
      expect(editorText(tester), 'Their text.');
      expect(find.text('Unsaved changes'), findsNothing);
      expect(server.requests.where((r) => r.method == 'PUT'), hasLength(1));
    });

    testWidgets('keep editing changes nothing', (tester) async {
      final server = await refused(tester);
      await tapText(tester, 'Keep editing');
      expect(editorText(tester), 'Mine.');
      expect(find.text('Unsaved changes'), findsOneWidget);
      expect(server.requests.where((r) => r.method == 'PUT'), hasLength(1));
    });

    testWidgets('a scene deleted of prose meanwhile compares against nothing', (
      tester,
    ) async {
      var puts = 0;
      final server = editorServer()
        ..on(putPath(0), (o) {
          puts++;
          if (puts == 1) {
            return Reply.problem(
              412,
              'manuscript.stale_revision',
              more: {'current_revision': null},
            );
          }
          return Reply.ok(revisionJson(0, text: 'Mine.', words: 1));
        });
      await openWrite(tester, server);
      await type(tester, 'Mine.');
      await tapText(tester, 'Save revision');
      await tapText(tester, 'Keep mine');
      final second = server.requests.where((r) => r.method == 'PUT').last;
      expect(second.headers['If-Match'], '"none"');
    });
  });

  group('unsaved text', () {
    testWidgets('survives moving to another scene and is offered back', (
      tester,
    ) async {
      final container = await openWrite(tester, editorServer());
      await type(tester, 'Half a sentence');
      expect(container.read(draftsProvider), hasLength(1));
      await pickScene(tester, 1);
      expect(editorText(tester), 'Beta text.');
      await pickScene(tester, 0);
      expect(editorText(tester), 'Alpha one.\n\nAlpha two.');
      expect(
        find.text('You have unsaved changes from earlier on this scene.'),
        findsOneWidget,
      );
      await tapText(tester, 'Restore them');
      expect(editorText(tester), 'Half a sentence');
    });

    testWidgets('can be discarded', (tester) async {
      final container = await openWrite(tester, editorServer());
      await type(tester, 'Half a sentence');
      await pickScene(tester, 1);
      await pickScene(tester, 0);
      await tapText(tester, 'Discard them');
      expect(container.read(draftsProvider), isEmpty);
      expect(editorText(tester), 'Alpha one.\n\nAlpha two.');
    });

    testWidgets('is dropped once saved', (tester) async {
      final server = editorServer()
        ..on(
          putPath(0),
          (o) => Reply.ok(revisionJson(0, text: 'Done.', words: 1)),
        );
      final container = await openWrite(tester, server);
      await type(tester, 'Done.');
      await tapText(tester, 'Save revision');
      expect(container.read(draftsProvider), isEmpty);
    });

    testWidgets('is never written to disk', (tester) async {
      final container = await openWrite(tester, editorServer());
      await type(tester, 'Secret prose');
      final prefs = container.read(sharedPreferencesProvider);
      for (final key in prefs.getKeys()) {
        expect(
          '${prefs.get(key)}'.contains('Secret prose'),
          isFalse,
          reason: key,
        );
      }
    });
  });

  group('history', () {
    testWidgets('lists revisions newest first with author and current', (
      tester,
    ) async {
      await openWrite(tester, editorServer());
      expect(find.text('History'), findsOneWidget);
      expect(find.text('Step 1'), findsOneWidget);
      expect(find.text('Step 0'), findsOneWidget);
      expect(find.text('Current'), findsOneWidget);
      expect(find.text('Person'), findsOneWidget);
      expect(find.text('Model'), findsOneWidget);
      final newer = tester.getTopLeft(find.text('Step 1')).dy;
      final older = tester.getTopLeft(find.text('Step 0')).dy;
      expect(newer, lessThan(older));
    });

    testWidgets('show changes loads the diff against the previous revision', (
      tester,
    ) async {
      final server = editorServer()
        ..reply(
          'GET /v1/novels/$novelId/scenes/${sceneId(0)}/revisions/${revisionId(0, 1)}/diff',
          Reply.ok({
            'before': revisionId(0, 0),
            'after': revisionId(0, 1),
            'unchanged': false,
            'words_added': 2,
            'words_removed': 1,
            'changes': [
              {
                'op': 'equal',
                'before': ['Alpha one.'],
                'after': ['Alpha one.'],
              },
              {
                'op': 'replace',
                'before': ['Old line.'],
                'after': ['New line here.'],
              },
            ],
          }),
        );
      await openWrite(tester, server);
      await tester.tap(find.text('Show changes').first);
      await tester.pumpAndSettle();
      expect(find.text('2 words added, 1 words removed'), findsOneWidget);
      expect(find.text('Old line.'), findsOneWidget);
      expect(find.text('New line here.'), findsOneWidget);
      expect(find.text('Hide changes'), findsOneWidget);
    });

    testWidgets('the first revision says it is the first', (tester) async {
      final server = editorServer()
        ..reply(
          'GET /v1/novels/$novelId/scenes/${sceneId(0)}/revisions/${revisionId(0, 0)}/diff',
          Reply.ok({
            'before': null,
            'after': revisionId(0, 0),
            'unchanged': false,
            'words_added': 3,
            'words_removed': 0,
            'changes': [
              {
                'op': 'insert',
                'before': <String>[],
                'after': ['All new.'],
              },
            ],
          }),
        );
      await openWrite(tester, server);
      await tester.tap(find.text('Show changes').last);
      await tester.pumpAndSettle();
      expect(find.text('First revision'), findsOneWidget);
    });

    testWidgets(
      'restore saves the old text as a new revision on the current head',
      (tester) async {
        final server = editorServer()
          ..reply(
            'GET /v1/novels/$novelId/scenes/${sceneId(0)}/revisions/${revisionId(0, 0)}',
            Reply.ok({
              ...revisionJson(0, text: 'Original text.', words: 2),
              'id': revisionId(0, 0),
            }),
          )
          ..on(
            putPath(0),
            (o) => Reply.ok(revisionJson(0, text: 'Original text.', words: 2)),
          );
        await openWrite(tester, server);
        await tester.tap(find.text('Restore this version'));
        await tester.pumpAndSettle();
        final put = lastPut(server);
        expect((put.data as Map)['text'], 'Original text.');
        expect(put.headers['If-Match'], '"${revisionJson(0)['id']}"');
      },
    );

    testWidgets('restore is off while there are unsaved changes', (
      tester,
    ) async {
      await openWrite(tester, editorServer());
      await type(tester, 'typing');
      final button = tester.widget<ShadButton>(
        find.ancestor(
          of: find.text('Restore this version'),
          matching: find.byType(ShadButton),
        ),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('a viewer cannot restore', (tester) async {
      await openWrite(tester, editorServer(role: 'viewer'));
      final button = tester.widget<ShadButton>(
        find.ancestor(
          of: find.text('Restore this version'),
          matching: find.byType(ShadButton),
        ),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('a narrow window puts history behind a button', (tester) async {
      await openWrite(tester, editorServer(), size: const Size(500, 1400));
      expect(find.text('Step 1'), findsNothing);
      await tester.tap(find.text('History').first);
      await tester.pumpAndSettle();
      expect(find.text('Step 1'), findsOneWidget);
    });
  });

  group('update canon from my edit', () {
    testWidgets('starts a revise job with a key and no budget by default', (
      tester,
    ) async {
      final server = editorServer()
        ..on(
          'POST /v1/novels/$novelId/scenes/${sceneId(0)}/revise',
          (o) => Reply(202, jobJson('queued', kind: 'revise')),
        );
      await openWrite(tester, server);
      await tapText(tester, 'Update canon from my edit');
      await tapText(tester, 'Start the job');
      final post = server.requests.firstWhere(
        (r) => r.path.endsWith('/revise'),
      );
      expect(
        post.headers['Idempotency-Key'],
        matches(RegExp(r'^[0-9a-f]{32}$')),
      );
      expect(
        (post.data as Map).containsKey('budget_usd')
            ? (post.data as Map)['budget_usd']
            : null,
        isNull,
      );
      expect(
        find.text('The job was started. Its progress will appear under Jobs.'),
        findsOneWidget,
      );
    });

    testWidgets('leads to the job it started', (tester) async {
      final server = editorServer()
        ..on(
          'POST /v1/novels/$novelId/scenes/${sceneId(0)}/revise',
          (o) => Reply(202, jobJson('queued', kind: 'revise')),
        )
        ..reply(
          'GET /v1/jobs/$jobId',
          Reply.ok(jobJson('queued', kind: 'revise')),
        );
      await openWrite(tester, server);
      await tapText(tester, 'Update canon from my edit');
      await tapText(tester, 'Start the job');
      await tapText(tester, 'Open job');
      expect(find.text('Re-read job'), findsOneWidget);
    });

    testWidgets('a limit is sent when given and checked while typing', (
      tester,
    ) async {
      final server = editorServer()
        ..on(
          'POST /v1/novels/$novelId/scenes/${sceneId(0)}/revise',
          (o) => Reply(202, jobJson('queued', kind: 'revise')),
        );
      await openWrite(tester, server);
      await tapText(tester, 'Update canon from my edit');
      await tester.enterText(find.byType(EditableText).last, '1,5');
      await tester.pump();
      expect(find.textContaining('Enter an amount like 1.50'), findsOneWidget);
      final off = tester.widget<ShadButton>(
        find.ancestor(
          of: find.text('Start the job'),
          matching: find.byType(ShadButton),
        ),
      );
      expect(off.onPressed, isNull);
      await tester.enterText(find.byType(EditableText).last, '1.50');
      await tester.pump();
      await tapText(tester, 'Start the job');
      final post = server.requests.firstWhere(
        (r) => r.path.endsWith('/revise'),
      );
      expect((post.data as Map)['budget_usd'], '1.50');
    });

    testWidgets('a running job blocks it, in words', (tester) async {
      final server = editorServer()
        ..on(
          'POST /v1/novels/$novelId/scenes/${sceneId(0)}/revise',
          (o) => Reply.problem(409, 'novel.has_active_jobs'),
        );
      await openWrite(tester, server);
      await tapText(tester, 'Update canon from my edit');
      await tapText(tester, 'Start the job');
      expect(
        find.textContaining('A job is working on this novel'),
        findsOneWidget,
      );
    });

    testWidgets('is off while there are unsaved changes, and says why', (
      tester,
    ) async {
      await openWrite(tester, editorServer());
      await type(tester, 'typing');
      expect(
        find.text('Save your changes first: the job reads the saved scene.'),
        findsOneWidget,
      );
      final button = tester.widget<ShadButton>(
        find.ancestor(
          of: find.text('Update canon from my edit'),
          matching: find.byType(ShadButton),
        ),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('does not appear for a scene with no prose', (tester) async {
      await openWrite(tester, editorServer(), scene: 2);
      expect(find.text('Update canon from my edit'), findsNothing);
    });
  });
}
