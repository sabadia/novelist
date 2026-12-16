import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show SelectableText;
import 'package:shadcn_ui/shadcn_ui.dart' show LucideIcons, ShadDialog;
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/core/preferences.dart';
import 'package:novelist_app/features/manuscript/reader_page.dart';
import 'package:novelist_app/features/manuscript/reader_settings.dart';

import '../support/app_harness.dart';
import '../support/fake_server.dart';
import '../support/novel_fixtures.dart';

const signedIn = {
  'servers.profiles':
      '[{"id":"p1","name":"Home","url":"http://localhost:8000"}]',
  'servers.active': 'p1',
};

Future<dynamic> open(
  WidgetTester tester,
  FakeServer server,
  String path, {
  Size? size,
}) async {
  final container = await pumpApp(
    tester,
    server: server,
    prefs: signedIn,
    tokens: const {'p1': 'nvl_good'},
    size: size ?? const Size(1100, 1500),
  );
  return container;
}

/// The prose widget showing exactly [text].
Finder selectable(String text) =>
    find.byWidgetPredicate((w) => w is SelectableText && w.data == text);

/// Opens the novel and one of its sections through the interface.
Future<dynamic> goTo(
  WidgetTester tester,
  FakeServer server,
  String section,
) async {
  final container = await open(tester, server, '/');
  await tester.tap(find.text('The Lighthouse').first);
  await tester.pumpAndSettle();
  await tester.tap(find.text(section).first);
  await tester.pumpAndSettle();
  return container;
}

FakeServer twoChapterServer({String role = 'owner'}) {
  final outline = {
    'chapters': [
      chapterJson(
        ordinal: 0,
        title: 'Arrival',
        outline: 'The ferry arrives at dusk.',
        scenes: [sceneJson(0), sceneJson(1, stale: true)],
      ),
      chapterJson(
        ordinal: 1,
        title: 'Curfew',
        outline: 'The bell rings.',
        scenes: [sceneJson(2, written: false)],
        summaryStale: true,
      ),
    ],
  };
  return novelServer(role: role, outline: outline)
    ..reply(
      'GET /v1/novels/$novelId/scenes/${sceneId(0)}/text',
      Reply.ok(revisionJson(0, text: 'Alpha one.\n\nAlpha two.', words: 4)),
    )
    ..reply(
      'GET /v1/novels/$novelId/scenes/${sceneId(1)}/text',
      Reply.ok(revisionJson(1, text: 'Beta text here.', words: 3)),
    );
}

void main() {
  group('the outline', () {
    testWidgets('lists chapters with their scenes, collapsed until opened', (
      tester,
    ) async {
      await goTo(tester, twoChapterServer(), 'Outline');
      expect(find.text('Arrival'), findsOneWidget);
      expect(find.text('Curfew'), findsOneWidget);
      // Numbered as the server numbers them: from one.
      expect(find.text('Chapter 1'), findsOneWidget);
      expect(find.text('Chapter 2'), findsOneWidget);
      expect(find.text('2 scenes'), findsOneWidget);
      expect(find.text('Scene 1'), findsNothing, reason: 'closed');
      await tester.tap(find.text('Arrival'));
      await tester.pumpAndSettle();
      expect(find.text('Scene 1'), findsOneWidget);
      expect(
        find.text('Needs review'),
        findsOneWidget,
        reason: 'the stale scene',
      );
      expect(find.text('Written'), findsWidgets);
    });

    testWidgets('a stale summary and an unwritten scene are marked', (
      tester,
    ) async {
      await goTo(tester, twoChapterServer(), 'Outline');
      expect(find.text('Summary out of date'), findsOneWidget);
      await tester.tap(find.text('Curfew'));
      await tester.pumpAndSettle();
      expect(find.text('Not written'), findsOneWidget);
    });

    testWidgets('an empty novel says so', (tester) async {
      await goTo(
        tester,
        novelServer(outline: {'chapters': <Object?>[]}),
        'Outline',
      );
      expect(find.text('This novel has no chapters yet.'), findsOneWidget);
    });

    testWidgets('a viewer cannot add or edit', (tester) async {
      await goTo(tester, twoChapterServer(role: 'viewer'), 'Outline');
      expect(find.text('Add chapter'), findsNothing);
      await tester.tap(find.text('Arrival'));
      await tester.pumpAndSettle();
      expect(find.text('Edit chapter'), findsNothing);
      expect(find.text('Edit scene'), findsNothing);
    });

    testWidgets('adding a chapter sends its title and outline', (tester) async {
      final server = twoChapterServer()
        ..on(
          'POST /v1/novels/$novelId/chapters',
          (o) => Reply(201, chapterJson(ordinal: 2)),
        );
      await goTo(tester, server, 'Outline');
      await tester.tap(find.text('Add chapter').first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).at(0), 'Storm');
      await tester.enterText(find.byType(EditableText).at(1), 'The sea rises.');
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      final post = server.requests.firstWhere(
        (r) => r.method == 'POST' && r.path.endsWith('/chapters'),
      );
      expect((post.data as Map)['title'], 'Storm');
      expect((post.data as Map)['outline'], 'The sea rises.');
    });

    testWidgets('editing a chapter sends the version it was based on', (
      tester,
    ) async {
      final server = twoChapterServer()
        ..on(
          'PATCH /v1/novels/$novelId/chapters/${chapterJson(ordinal: 0)['id']}',
          (o) =>
              Reply.ok(chapterJson(ordinal: 0, title: 'Landing', version: 2)),
        );
      await goTo(tester, server, 'Outline');
      await tester.tap(find.text('Arrival'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit chapter'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).at(0), 'Landing');
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      final patch = server.requests.firstWhere((r) => r.method == 'PATCH');
      expect(patch.headers['If-Match'], '"1"');
      expect((patch.data as Map)['title'], 'Landing');
    });

    testWidgets(
      'a scene can be added only to the last chapter, and it says so',
      (tester) async {
        await goTo(tester, twoChapterServer(), 'Outline');
        await tester.tap(find.text('Arrival'));
        await tester.pumpAndSettle();
        expect(find.text('Add scene'), findsNothing);
        expect(
          find.text('Scenes can only be added to the last chapter.'),
          findsOneWidget,
        );
        await tester.tap(find.text('Curfew'));
        await tester.pumpAndSettle();
        expect(find.text('Add scene'), findsOneWidget);
      },
    );

    testWidgets('a running job blocks a change, in words', (tester) async {
      final server = twoChapterServer()
        ..on(
          'POST /v1/novels/$novelId/chapters',
          (o) => Reply.problem(409, 'novel.has_active_jobs'),
        );
      await goTo(tester, server, 'Outline');
      await tester.tap(find.text('Add chapter').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('A job is working on this novel'),
        findsOneWidget,
      );
    });

    testWidgets('a scene the server cannot place is explained as such', (
      tester,
    ) async {
      final server = twoChapterServer()
        ..on(
          'POST /v1/novels/$novelId/chapters/${chapterJson(ordinal: 1)['id']}/scenes',
          (o) => Reply.problem(409, 'outline.insert_unsupported'),
        );
      await goTo(tester, server, 'Outline');
      await tester.tap(find.text('Curfew'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add scene'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(ShadDialog),
          matching: find.text('Scenes can only be added to the last chapter.'),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('A job is working'), findsNothing);
    });

    testWidgets('a scene brief edit is sent with its version', (tester) async {
      final server = twoChapterServer()
        ..on(
          'PATCH /v1/novels/$novelId/scenes/${sceneId(0)}',
          (o) => Reply.ok(sceneJson(0)),
        );
      await goTo(tester, server, 'Outline');
      await tester.tap(find.text('Arrival'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit scene').first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).at(0), 'New brief');
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      final patch = server.requests.firstWhere((r) => r.method == 'PATCH');
      expect(patch.headers['If-Match'], '"1"');
      expect((patch.data as Map)['brief'], 'New brief');
    });

    testWidgets('hundreds of chapters build lazily', (tester) async {
      final chapters = [
        for (var i = 0; i < 400; i++)
          chapterJson(
            ordinal: i,
            title: 'Chapter title $i',
            scenes: [sceneJson(0)],
          ),
      ];
      final server = novelServer(outline: {'chapters': chapters});
      await open(tester, server, '/');
      await tester.tap(find.text('The Lighthouse').first);
      // A large answer is decoded off the main isolate, which fake time cannot
      // see, so let real time pass and then draw the frames.
      Future<void> letIsolatesFinish(Finder until) async {
        for (var i = 0; i < 40 && until.evaluate().isEmpty; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 250)),
          );
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      await letIsolatesFinish(find.text('Delete novel'));
      await tester.ensureVisible(find.text('Outline').first);
      await tester.tap(find.text('Outline').first);
      await letIsolatesFinish(find.text('Chapter title 0'));
      expect(find.text('Chapter title 0'), findsOneWidget);
      expect(
        find.text('Chapter title 399'),
        findsNothing,
        reason: 'not built until scrolled to',
      );
      expect(find.byType(Text).evaluate().length, lessThan(250));
    });
  });

  group('the reader', () {
    testWidgets('shows the first written chapter with its scenes\' prose', (
      tester,
    ) async {
      await goTo(tester, twoChapterServer(), 'Read');
      expect(find.text('Chapter 1: Arrival'), findsOneWidget);
      expect(selectable('Alpha one.'), findsOneWidget);
      expect(selectable('Alpha two.'), findsOneWidget);
      expect(selectable('Beta text here.'), findsOneWidget);
      expect(find.text('⁂'), findsOneWidget, reason: 'between the two scenes');
    });

    testWidgets(
      'moves between chapters, and says when a scene is not written',
      (tester) async {
        await goTo(tester, twoChapterServer(), 'Read');
        await tester.tap(find.byIcon(LucideIcons.chevronRight));
        await tester.pumpAndSettle();
        expect(find.text('Chapter 2: Curfew'), findsOneWidget);
        expect(
          find.text('This scene has not been written yet.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('a novel with nothing written says so', (tester) async {
      final outline = {
        'chapters': [
          chapterJson(ordinal: 0, scenes: [sceneJson(0, written: false)]),
        ],
      };
      await goTo(tester, novelServer(outline: outline), 'Read');
      expect(find.text('Nothing has been written yet.'), findsOneWidget);
    });

    testWidgets(
      'a scene that fails to load shows an error for it and a retry',
      (tester) async {
        final server = twoChapterServer()
          ..reply(
            'GET /v1/novels/$novelId/scenes/${sceneId(1)}/text',
            Reply.problem(500, 'internal.error'),
          );
        await goTo(tester, server, 'Read');
        expect(
          selectable('Alpha one.'),
          findsOneWidget,
          reason: 'the other scene is fine',
        );
        expect(find.textContaining('The server had a problem'), findsOneWidget);
        expect(find.text('Try again'), findsOneWidget);
      },
    );

    testWidgets('the text size setting is applied and kept', (tester) async {
      final container = await goTo(tester, twoChapterServer(), 'Read');
      double size() => tester
          .widget<SelectableText>(selectable('Alpha one.'))
          .style!
          .fontSize!;
      expect(size(), 18);
      await tester.tap(find.byIcon(LucideIcons.plus));
      await tester.pumpAndSettle();
      expect(size(), 20);
      expect(
        container.read(sharedPreferencesProvider).getDouble('reader.size'),
        20,
      );
    });

    testWidgets('Bangla prose is shown in the reading serif', (tester) async {
      final outline = {
        'chapters': [
          chapterJson(ordinal: 0, scenes: [sceneJson(0)]),
        ],
      };
      final server = novelServer(outline: outline)
        ..reply(
          'GET /v1/novels/$novelId/scenes/${sceneId(0)}/text',
          Reply.ok(revisionJson(0, text: 'সে ধীরে দরজা খুলল।', language: 'bn')),
        );
      await goTo(tester, server, 'Read');
      final text = tester.widget<SelectableText>(
        selectable('সে ধীরে দরজা খুলল।'),
      );
      expect(text.style!.fontFamily, 'NotoSerifBengali');
    });
  });

  group('the reading settings and paragraphs', () {
    test('paragraphs split on blank lines and drop empties', () {
      expect(splitParagraphs('a\n\nb\n  \n\nc'), ['a', 'b', 'c']);
      expect(splitParagraphs('one\ntwo'), ['one\ntwo']);
      expect(splitParagraphs('  \n\n '), isEmpty);
    });

    test('the size stays within its bounds', () {
      const s = ReaderSettings();
      expect(s.copyWith(fontSize: 100).fontSize, ReaderSettings.maxSize);
      expect(s.copyWith(fontSize: 2).fontSize, ReaderSettings.minSize);
    });
  });
}
