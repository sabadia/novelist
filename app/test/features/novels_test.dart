import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/core/format.dart';
import 'package:novelist_app/features/novels/limits.dart';
import 'package:novelist_app/features/novels/novel_draft.dart';
import 'package:novelist_app/features/novels/novel_overview.dart';
import 'package:novelist_client/novelist_client.dart';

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
  FakeServer server, {
  Size size = const Size(1100, 1500),
}) => pumpApp(
  tester,
  server: server,
  prefs: signedIn,
  tokens: const {'p1': 'nvl_good'},
  size: size,
);

Future<void> tapText(
  WidgetTester tester,
  String text, {
  bool last = false,
}) async {
  final finder = last ? find.text(text).last : find.text(text).first;
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('the list', () {
    testWidgets('shows each novel with its language and premise', (
      tester,
    ) async {
      await open(
        tester,
        novelServer(
          novels: [
            novelJson(),
            novelJson(
              id: '99999999-9999-4999-8999-999999999999',
              title: 'নদীর ধারে',
              language: 'bn',
              premise: 'একটি গ্রাম।',
            ),
          ],
        ),
      );
      expect(find.text('The Lighthouse'), findsOneWidget);
      expect(find.text('A keeper, a ferry and a curfew.'), findsOneWidget);
      expect(find.text('নদীর ধারে'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Bangla'), findsOneWidget);
    });

    testWidgets('an editor sees the button, a viewer does not', (tester) async {
      await open(tester, novelServer(role: 'editor', empty: true));
      expect(find.text('New novel'), findsWidgets);
      expect(
        find.text('You have no novels yet. Create one to begin.'),
        findsOneWidget,
      );
    });

    testWidgets('a viewer is told nothing has been shared', (tester) async {
      await open(tester, novelServer(role: 'viewer', empty: true));
      expect(find.text('New novel'), findsNothing);
      expect(
        find.text('No novel has been shared with you yet.'),
        findsOneWidget,
      );
    });

    testWidgets('a failing server shows an error with a retry', (tester) async {
      final server = novelServer()
        ..reply('GET /v1/novels', Reply.problem(500, 'internal.error'));
      await open(tester, server);
      expect(find.textContaining('The server had a problem'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });
  });

  group('creating a novel', () {
    Future<void> openDialog(WidgetTester tester, FakeServer server) async {
      await open(tester, server);
      await tapText(tester, 'New novel');
    }

    testWidgets('a title is required and nothing is sent without one', (
      tester,
    ) async {
      final server = novelServer(empty: true);
      await openDialog(tester, server);
      await tapText(tester, 'Create novel');
      expect(find.text('This is required.'), findsOneWidget);
      expect(server.requests.where((r) => r.method == 'POST'), isEmpty);
    });

    testWidgets('too long a text is caught as you type, with a count', (
      tester,
    ) async {
      await openDialog(tester, novelServer(empty: true));
      await tester.enterText(find.byType(EditableText).first, 'x' * 201);
      await tester.pump();
      expect(
        find.text('At most 200 characters (201 entered).'),
        findsOneWidget,
      );
      expect(find.text('201 / 200'), findsOneWidget);
    });

    testWidgets('a good form is sent as typed and opens the new novel', (
      tester,
    ) async {
      final server = novelServer(
        empty: true,
      )..on('POST /v1/novels', (o) => Reply(201, novelJson(title: 'New Tide')));
      await openDialog(tester, server);
      await tester.enterText(find.byType(EditableText).at(0), 'New Tide');
      await tester.enterText(
        find.byType(EditableText).at(1),
        'A harbour town.',
      );
      await tapText(tester, 'Bangla');
      await tapText(tester, 'Create novel');
      final post = server.requests.firstWhere((r) => r.method == 'POST');
      final body = post.data as Map;
      expect(body['title'], 'New Tide');
      expect(body['language'], 'bn');
      expect(body['premise'], 'A harbour town.');
      expect(
        find.text('Overview'),
        findsOneWidget,
        reason: 'on the novel page now',
      );
    });

    testWidgets('the server\'s field errors appear under the field', (
      tester,
    ) async {
      final server = novelServer(empty: true)
        ..on(
          'POST /v1/novels',
          (o) => Reply.problem(
            422,
            'request.invalid',
            more: {
              'errors': [
                {
                  'location': ['body', 'title'],
                  'type': 'string_pattern_mismatch',
                },
              ],
            },
          ),
        );
      await openDialog(tester, server);
      await tester.enterText(find.byType(EditableText).at(0), 'Odd');
      await tapText(tester, 'Create novel');
      expect(find.text('string_pattern_mismatch'), findsOneWidget);
    });
  });

  group('a novel', () {
    testWidgets('the overview shows progress, counts and spend', (
      tester,
    ) async {
      final server = novelServer(
        usage: usageJson(
          words: 12345,
          total: '0.420000',
          budget: '5',
          remaining: '4.58',
        ),
      );
      await open(tester, server);
      await tapText(tester, 'The Lighthouse');
      expect(find.text('3 of 4 scenes written'), findsOneWidget);
      expect(find.text('12,345'), findsOneWidget);
      expect(find.text('\$0.42'), findsOneWidget);
      expect(find.text('\$4.58'), findsOneWidget);
      expect(find.text('Scenes to review'), findsOneWidget);
    });

    testWidgets('a viewer sees progress without the spending', (tester) async {
      final server = novelServer(role: 'viewer');
      await open(tester, server);
      await tapText(tester, 'The Lighthouse');
      expect(find.text('3 of 4 scenes written'), findsOneWidget);
      expect(find.text('Chapters'), findsOneWidget);
      expect(find.text('Spent'), findsNothing);
      expect(find.text('Budget left'), findsNothing);
      expect(find.text('Words'), findsNothing);
      expect(server.requests.where((r) => r.path.endsWith('/usage')), isEmpty);
    });

    testWidgets('no cap is said as such', (tester) async {
      await open(tester, novelServer());
      await tapText(tester, 'The Lighthouse');
      expect(find.text('No cap'), findsOneWidget);
    });

    testWidgets('a working job is announced', (tester) async {
      await open(tester, novelServer(jobs: [jobJson('running')]));
      await tapText(tester, 'The Lighthouse');
      expect(find.text('A job is running: Writing'), findsOneWidget);
    });

    testWidgets('a job paused for money is announced differently', (
      tester,
    ) async {
      await open(tester, novelServer(jobs: [jobJson('paused_for_budget')]));
      await tapText(tester, 'The Lighthouse');
      expect(find.textContaining('A job is paused'), findsOneWidget);
    });

    testWidgets('a finished job is not announced', (tester) async {
      await open(tester, novelServer(jobs: [jobJson('succeeded')]));
      await tapText(tester, 'The Lighthouse');
      expect(find.textContaining('A job is'), findsNothing);
    });

    testWidgets('a novel that is not there says so', (tester) async {
      final server = novelServer()
        ..reply(
          'GET /v1/novels/$novelId',
          Reply.problem(404, 'storage.not_found'),
        );
      await open(tester, server);
      await tapText(tester, 'The Lighthouse');
      expect(find.textContaining('does not exist'), findsOneWidget);
    });
  });

  testWidgets('a narrow window scrolls the section row to the open part', (
    tester,
  ) async {
    final container = await open(
      tester,
      novelServer(),
      size: const Size(420, 900),
    );
    await tapText(tester, 'The Lighthouse');
    final chip = find.text('Spend and models');
    expect(tester.getTopLeft(chip).dx, greaterThan(420), reason: 'off screen');
    // Arriving from elsewhere, as a link to a section does.
    (container as ProviderContainer)
        .read(routerProvider)
        .go('/novels/$novelId/spend');
    await tester.pumpAndSettle();
    final shown = tester.getRect(chip);
    expect(shown.left, greaterThanOrEqualTo(0));
    expect(shown.right, lessThanOrEqualTo(420));
  });

  group('the brief', () {
    Future<void> openBrief(WidgetTester tester, FakeServer server) async {
      await open(tester, server);
      await tapText(tester, 'The Lighthouse');
      await tapText(tester, 'Brief');
    }

    testWidgets('an edit is sent with the version it was based on', (
      tester,
    ) async {
      final server = novelServer()
        ..on(
          'PATCH /v1/novels/$novelId',
          (o) => Reply.ok(novelJson(title: 'Renamed', version: 4)),
        );
      await openBrief(tester, server);
      await tester.enterText(find.byType(EditableText).at(0), 'Renamed');
      await tapText(tester, 'Save changes');
      final patch = server.requests.firstWhere((r) => r.method == 'PATCH');
      expect(patch.headers['If-Match'], '"3"');
      expect((patch.data as Map)['title'], 'Renamed');
      expect(find.text('Saved.'), findsOneWidget);
    });

    testWidgets('a stale edit is explained and the text stays', (tester) async {
      final server = novelServer()
        ..on(
          'PATCH /v1/novels/$novelId',
          (o) => Reply.problem(412, 'precondition.failed'),
        );
      await openBrief(tester, server);
      await tester.enterText(find.byType(EditableText).at(0), 'My edit');
      await tapText(tester, 'Save changes');
      expect(find.textContaining('Someone changed this novel'), findsOneWidget);
      expect(find.text('My edit'), findsOneWidget);
    });

    testWidgets('a viewer reads but cannot save', (tester) async {
      await openBrief(tester, novelServer(role: 'viewer'));
      expect(
        find.text('You can read this novel but not change it.'),
        findsOneWidget,
      );
      expect(find.text('Save changes'), findsNothing);
    });

    testWidgets('the language cannot be changed here', (tester) async {
      await openBrief(tester, novelServer());
      expect(find.text('Language of the novel'), findsNothing);
    });
  });

  group('deleting', () {
    Future<void> openNovel(WidgetTester tester, FakeServer server) async {
      await open(tester, server);
      await tapText(tester, 'The Lighthouse');
    }

    testWidgets('only an owner sees the button', (tester) async {
      await openNovel(
        tester,
        novelServer(role: 'editor', grants: {novelId: 'editor'}),
      );
      expect(find.text('Delete novel'), findsNothing);
    });

    testWidgets('the title must be typed, and then the novel goes', (
      tester,
    ) async {
      final server = novelServer()
        ..on('DELETE /v1/novels/$novelId', (o) => const Reply(204));
      await openNovel(tester, server);
      await tapText(tester, 'Delete novel');
      expect(find.textContaining('Delete “The Lighthouse”?'), findsOneWidget);
      await tapText(tester, 'Delete forever');
      expect(
        server.requests.where((r) => r.method == 'DELETE'),
        isEmpty,
        reason: 'not before the title is typed',
      );

      await tester.enterText(find.byType(EditableText).last, 'The Lighthouse');
      await tester.pump();
      await tapText(tester, 'Delete forever');
      expect(server.requests.where((r) => r.method == 'DELETE'), hasLength(1));
      expect(find.text('Overview'), findsNothing, reason: 'back on the list');
    });

    testWidgets('a running job blocks it, in words', (tester) async {
      final server = novelServer()
        ..on(
          'DELETE /v1/novels/$novelId',
          (o) => Reply.problem(409, 'novel.has_active_jobs'),
        );
      await openNovel(tester, server);
      await tapText(tester, 'Delete novel');
      await tester.enterText(find.byType(EditableText).last, 'The Lighthouse');
      await tester.pump();
      await tapText(tester, 'Delete forever');
      expect(
        find.textContaining('A job is working on this novel'),
        findsOneWidget,
      );
    });
  });

  group('the numbers', () {
    NovelStats stats({List<JobView> jobs = const []}) {
      final outline = standardSerializers.deserializeWith(
        Outline.serializer,
        outlineJson(written: 3, unwritten: 2, stale: 2),
      )!;
      final usage = standardSerializers.deserializeWith(
        UsageView.serializer,
        usageJson(),
      )!;
      return NovelStats.from(outline, usage, jobs);
    }

    test('scenes, written and stale are counted', () {
      final s = stats();
      expect(s.chapters, 1);
      expect(s.scenes, 5);
      expect(s.written, 3);
      expect(s.stale, 2);
      expect(s.progress, closeTo(0.6, 1e-9));
    });

    test('a novel with no scenes has zero progress, not NaN', () {
      final outline = standardSerializers.deserializeWith(Outline.serializer, {
        'chapters': <Object?>[],
      })!;
      final usage = standardSerializers.deserializeWith(
        UsageView.serializer,
        usageJson(words: 0),
      )!;
      expect(NovelStats.from(outline, usage, const []).progress, 0);
    });

    test('money is shown with at least cents and no useless zeros', () {
      expect(formatUsd('0.420000'), '\$0.42');
      expect(formatUsd('12'), '\$12.00');
      expect(formatUsd('0.000125'), '\$0.000125');
      expect(formatUsd('1.5'), '\$1.50');
      expect(formatUsd('0'), '\$0.00');
      expect(formatUsd('abc'), 'abc');
    });

    test('counts follow the language of the interface', () {
      expect(formatCount(12345, 'en'), '12,345');
      expect(formatCount(1234567, 'bn'), contains('১২'));
    });
  });

  group('limits and the form rules', () {
    test('the server\'s numbers win and the defaults fill in', () {
      final info = standardSerializers.deserializeWith(
        Info.serializer,
        FakeServer.infoJson()..['limits'] = {'title': 100},
      )!;
      final limits = Limits.fromInfo(info);
      expect(limits['title'], 100);
      expect(limits['premise'], 20000, reason: 'default');
      expect(Limits.fromInfo(null)['title'], 200);
    });

    test('characters are counted as the server counts them', () {
      const limits = Limits({'title': 3});
      // Three Bangla letters with their vowel signs are more UTF-16 units than code points.
      expect(
        validateNovelDraft(const NovelDraft(title: 'কখগ'), limits),
        isEmpty,
      );
      expect(
        validateNovelDraft(const NovelDraft(title: '😀😀😀'), limits),
        isEmpty,
      );
      expect(
        validateNovelDraft(
          const NovelDraft(title: '😀😀😀😀'),
          limits,
        )['title']!.fault,
        FieldFault.tooLong,
      );
    });

    test('blank is required, and long premise is flagged', () {
      final issues = validateNovelDraft(
        NovelDraft(title: '   ', premise: 'x' * 20001),
        const Limits({}),
      );
      expect(issues['title']!.fault, FieldFault.required);
      expect(issues['premise']!.fault, FieldFault.tooLong);
      expect(issues.containsKey('style_guide'), isFalse);
    });
  });
}
