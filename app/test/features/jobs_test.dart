import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/core/sse/job_follower.dart';
import 'package:novelist_app/features/jobs/job_panel.dart';
import 'package:novelist_app/features/jobs/job_text.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show ShadButton, ShadSwitch;

import '../support/app_harness.dart';
import '../support/fake_events.dart';
import '../support/fake_server.dart';
import '../support/novel_fixtures.dart';

const signedIn = {
  'servers.profiles':
      '[{"id":"p1","name":"Home","url":"http://localhost:8000"}]',
  'servers.active': 'p1',
};

const setupPath = 'POST /v1/novels/$novelId/jobs/setup';
const jobPath = 'GET /v1/jobs/$jobId';

/// A novel with no chapters yet, and a job that answers as [job] says.
FakeServer jobServer({
  String role = 'owner',
  Map<String, Object?> Function()? job,
  bool workerAlive = true,
  Map<String, Object?>? info,
  Map<String, Object?>? outline,
}) =>
    novelServer(
        role: role,
        outline: outline ?? {'chapters': <Object?>[]},
        jobs: job == null ? const [] : [job()],
      )
      ..reply('GET /v1/info', Reply.ok(info ?? FakeServer.infoJson()))
      ..reply(
        'GET /v1/admin/worker',
        Reply.ok({
          'alive': workerAlive,
          'alive_within_seconds': 60,
          'queued_jobs': 0,
          'running_jobs': 0,
          'workers': <Object?>[],
        }),
      )
      ..on(jobPath, (o) => Reply.ok((job ?? () => jobJson('running'))()))
      ..reply('GET /v1/jobs/$jobId/usage', Reply.ok(jobUsageJson()));

Future<void> start(
  WidgetTester tester,
  FakeServer server, {
  FakeEvents? events,
}) async {
  await pumpApp(
    tester,
    server: server,
    events: events,
    prefs: signedIn,
    tokens: const {'p1': 'nvl_good'},
    size: const Size(1300, 1600),
  );
  await tester.tap(find.text('The Lighthouse').first);
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label).last);
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

/// Opens the newest job of the novel.
Future<void> openJob(
  WidgetTester tester,
  FakeServer server, {
  FakeEvents? events,
}) async {
  await start(tester, server, events: events);
  await tapText(tester, 'Jobs');
}

Future<void> openSetup(WidgetTester tester, FakeServer server) async {
  await start(tester, server);
  await tapText(tester, 'Set up this novel');
}

/// [text] in the job panel, not in the history list beside it.
Finder inPanel(String text) =>
    find.descendant(of: find.byType(JobPanel), matching: find.text(text));

Iterable<String> sent(FakeServer server) => [
  for (final r in server.requests)
    if (r.method != 'GET') '${r.method} ${r.path}',
];

bool enabled(WidgetTester tester, String label) =>
    tester
        .widget<ShadButton>(
          find.ancestor(
            of: find.text(label),
            matching: find.byType(ShadButton),
          ),
        )
        .onPressed !=
    null;

void main() {
  group('setting up', () {
    FakeServer setupServer({
      String role = 'owner',
      bool workerAlive = true,
      Map<String, Object?>? info,
    }) => jobServer(role: role, workerAlive: workerAlive, info: info)
      ..on(setupPath, (o) => Reply(202, jobJson('queued', kind: 'setup')))
      ..reply(jobPath, Reply.ok(jobJson('queued', kind: 'setup')));

    testWidgets('a novel without chapters offers it to an editor', (
      tester,
    ) async {
      await start(tester, setupServer());
      expect(find.text('Set up this novel'), findsOneWidget);
    });

    testWidgets('a viewer is not offered it', (tester) async {
      await start(tester, setupServer(role: 'viewer'));
      expect(find.text('Set up this novel'), findsNothing);
    });

    testWidgets('a novel with chapters is not offered it', (tester) async {
      await start(tester, jobServer(outline: outlineJson()));
      expect(find.text('Set up this novel'), findsNothing);
    });

    testWidgets('sends the form and opens the job', (tester) async {
      final server = setupServer();
      await openSetup(tester, server);
      // The premise is the starting point of the brief.
      expect(find.text('A keeper, a ferry and a curfew.'), findsOneWidget);
      final fields = find.byType(EditableText);
      await tester.enterText(fields.at(0), 'A lighthouse mystery.');
      await tester.enterText(fields.at(1), '5');
      await tester.enterText(fields.at(2), '2');
      await tester.enterText(fields.at(3), '1.50');
      await tester.tap(find.byType(ShadSwitch).last);
      await tester.pumpAndSettle();
      await tapText(tester, 'Start setup');

      final post = server.requests.singleWhere((r) => r.method == 'POST');
      final body = post.data as Map;
      expect(body['brief'], 'A lighthouse mystery.');
      expect(body['chapters'], 5);
      expect(body['scenes_per_chapter'], 2);
      expect(body['budget_usd'], '1.50');
      expect(body['gate_bible'], isFalse);
      expect(body['gate_outline'], isTrue);
      expect('${post.headers['Idempotency-Key']}', matches(r'^[0-9a-f]{32}$'));
      expect(find.text('Setup job'), findsOneWidget);
    });

    testWidgets('counts and budget out of range are not sent', (tester) async {
      final server = setupServer();
      await openSetup(tester, server);
      final fields = find.byType(EditableText);
      await tester.enterText(fields.at(1), '41');
      await tester.enterText(fields.at(2), '0');
      await tester.enterText(fields.at(3), '1,5');
      await tester.pumpAndSettle();
      expect(find.text('Enter a number from 1 to 40.'), findsOneWidget);
      expect(find.text('Enter a number from 1 to 12.'), findsOneWidget);
      expect(find.textContaining('Enter an amount like'), findsOneWidget);
      await tapText(tester, 'Start setup');
      expect(sent(server), isEmpty);
    });

    testWidgets('an empty brief is not sent', (tester) async {
      final server = setupServer();
      await openSetup(tester, server);
      await tester.enterText(find.byType(EditableText).first, '   ');
      await tapText(tester, 'Start setup');
      expect(find.text('This is required.'), findsOneWidget);
      expect(sent(server), isEmpty);
    });

    testWidgets('with no model configured it cannot be started', (
      tester,
    ) async {
      await openSetup(
        tester,
        setupServer(info: FakeServer.infoJson()..['models_configured'] = false),
      );
      expect(find.textContaining('no model configured'), findsOneWidget);
      expect(enabled(tester, 'Start setup'), isFalse);
    });

    testWidgets('an owner is told when no worker is running', (tester) async {
      await openSetup(tester, setupServer(workerAlive: false));
      expect(find.textContaining('No worker is running'), findsOneWidget);
      expect(enabled(tester, 'Start setup'), isTrue);
    });

    testWidgets('sending again keeps the key until the form changes', (
      tester,
    ) async {
      final server = setupServer()
        ..on(setupPath, (o) => Reply.problem(409, 'novel.has_active_jobs'));
      await openSetup(tester, server);
      await tapText(tester, 'Start setup');
      expect(find.textContaining('A job is working'), findsOneWidget);
      await tapText(tester, 'Start setup');
      await tester.enterText(find.byType(EditableText).first, 'Changed.');
      await tapText(tester, 'Start setup');
      final keys = [
        for (final r in server.requests)
          if (r.method == 'POST') r.headers['Idempotency-Key'],
      ];
      expect(keys, hasLength(3));
      expect(keys[1], keys[0]);
      expect(keys[2], isNot(keys[0]));
    });
  });

  group('a job', () {
    testWidgets('is followed with the token and told in words', (tester) async {
      final events = FakeEvents()
        ..push('status', {'from': 'queued', 'to': 'running'})
        ..push('setup.bible', {'characters': 4, 'facts': 12})
        ..push('setup.outline', {'chapters': 3, 'scenes': 9})
        ..end('succeeded');
      await openJob(
        tester,
        jobServer(job: () => jobJson('succeeded', kind: 'setup')),
        events: events,
      );
      expect(
        events.requests.single.headers['Authorization'],
        'Bearer nvl_good',
      );
      expect(events.requests.single.url.path, '/v1/jobs/$jobId/events/stream');
      expect(find.text('Setup job'), findsOneWidget);
      expect(inPanel('Finished'), findsOneWidget);
      expect(find.text('Now: Running'), findsOneWidget);
      expect(
        find.text('Story bible written: 4 characters, 12 facts'),
        findsOneWidget,
      );
      expect(
        find.text('Outline written: 3 chapters, 9 scenes'),
        findsOneWidget,
      );
      expect(find.text('Spent on this job: \$0.12'), findsOneWidget);
      expect(find.text('Cancel job'), findsNothing);
    });

    testWidgets('shows events as they arrive', (tester) async {
      final events = FakeEvents();
      await openJob(
        tester,
        jobServer(job: () => jobJson('running')),
        events: events,
      );
      expect(find.text('Nothing has happened yet.'), findsOneWidget);
      events.push('scene.committed', {
        'ordinal': 1,
        'words': 800,
        'repairs': 1,
        'unresolved': 0,
      });
      await tester.pumpAndSettle();
      expect(
        find.text('Scene 1 written: 800 words (1 repairs, 0 unresolved)'),
        findsOneWidget,
      );
      expect(find.text('Live'), findsOneWidget);
    });

    testWidgets('a waiting outline gate is approved', (tester) async {
      var job = jobJson('waiting_for_approval', kind: 'setup', gate: 'outline');
      final events = FakeEvents();
      final server = jobServer(job: () => job)
        ..on('POST /v1/jobs/$jobId/approve', (o) => Reply(202, job));
      await openJob(tester, server, events: events);
      expect(find.text('Approve the outline?'), findsOneWidget);
      await tapText(tester, 'Approve and continue');

      final post = server.requests.singleWhere((r) => r.method == 'POST');
      expect((post.data as Map)['gate'], 'outline');
      expect((post.data as Map)['approved'], isTrue);
      expect(find.textContaining('Your answer was sent'), findsOneWidget);
      expect(find.text('Approve and continue'), findsNothing);

      job = jobJson('running', kind: 'setup');
      events.push('status', {'from': 'waiting_for_approval', 'to': 'running'});
      await tester.pumpAndSettle();
      expect(find.text('Approve the outline?'), findsNothing);
      expect(find.textContaining('Your answer was sent'), findsNothing);
    });

    testWidgets('a gate can be reviewed before answering', (tester) async {
      await openJob(
        tester,
        jobServer(
          job: () => jobJson('waiting_for_approval', gate: 'outline'),
          outline: outlineJson(),
        ),
      );
      await tapText(tester, 'Review it');
      expect(
        find.textContaining('Reordering is not available'),
        findsOneWidget,
      );
    });

    testWidgets('declining asks first', (tester) async {
      final job = jobJson('waiting_for_approval', kind: 'setup', gate: 'bible');
      final server = jobServer(job: () => job)
        ..on('POST /v1/jobs/$jobId/approve', (o) => Reply(202, job));
      await openJob(tester, server);
      await tapText(tester, 'Decline');
      expect(find.text('Decline and stop the job?'), findsOneWidget);
      await tapText(tester, 'Cancel');
      expect(sent(server), isEmpty);

      await tapText(tester, 'Decline');
      await tapText(tester, 'Decline');
      final post = server.requests.singleWhere((r) => r.method == 'POST');
      expect((post.data as Map)['gate'], 'bible');
      expect((post.data as Map)['approved'], isFalse);
    });

    testWidgets('a gate the server does not name is explained', (tester) async {
      await openJob(
        tester,
        jobServer(job: () => jobJson('waiting_for_approval')),
      );
      expect(find.textContaining('does not say which'), findsOneWidget);
      expect(find.text('Approve and continue'), findsNothing);
    });

    testWidgets('a paused job gets a higher limit, then resumes', (
      tester,
    ) async {
      final job = jobJson('paused_for_budget');
      final server = jobServer(job: () => job)
        ..on('PUT /v1/jobs/$jobId/budget', (o) => Reply.ok(job))
        ..on('POST /v1/jobs/$jobId/resume', (o) => Reply(202, job));
      await openJob(tester, server);
      expect(find.textContaining('This job has spent \$0.12'), findsOneWidget);
      expect(enabled(tester, 'Raise the limit and continue'), isFalse);
      await tester.enterText(find.byType(EditableText).last, '2.5');
      await tester.pumpAndSettle();
      await tapText(tester, 'Raise the limit and continue');

      expect(sent(server), [
        'PUT /v1/jobs/$jobId/budget',
        'POST /v1/jobs/$jobId/resume',
      ]);
      final put = server.requests.singleWhere((r) => r.method == 'PUT');
      expect((put.data as Map)['usd'], '2.5');
    });

    testWidgets('a budget pause is noticed from its event alone', (
      tester,
    ) async {
      var job = jobJson('running');
      final events = FakeEvents();
      await openJob(tester, jobServer(job: () => job), events: events);
      job = jobJson('paused_for_budget');
      events.push('paused_for_budget');
      await tester.pumpAndSettle();
      expect(find.text('The spending limit was reached'), findsOneWidget);
      expect(
        find.text('Paused: the spending limit was reached'),
        findsOneWidget,
      );
    });

    testWidgets('a failed job is explained and can be resumed', (tester) async {
      var job = jobJson('failed', errorCode: 'llm.request_failed');
      final events = FakeEvents()..end('failed');
      final server = jobServer(job: () => job)
        ..on('POST /v1/jobs/$jobId/resume', (o) {
          job = jobJson('running');
          events.endsWith = null;
          return Reply(202, job);
        });
      await openJob(tester, server, events: events);
      expect(
        find.descendant(
          of: find.byType(JobPanel),
          matching: find.textContaining('no fallback could answer'),
        ),
        findsOneWidget,
      );
      await tapText(tester, 'Resume job');
      expect(inPanel('Running'), findsOneWidget);
      // Following had ended, so it starts again and hears what comes next.
      expect(events.requests, hasLength(2));
      events.push('scene.committed', {'ordinal': 3, 'words': 10});
      await tester.pumpAndSettle();
      expect(find.text('Scene 3 written: 10 words'), findsOneWidget);
    });

    testWidgets('cancelling asks first', (tester) async {
      var job = jobJson('running');
      final server = jobServer(job: () => job)
        ..on('POST /v1/jobs/$jobId/cancel', (o) {
          job = jobJson('cancelled');
          return Reply.ok(job);
        });
      await openJob(tester, server);
      await tapText(tester, 'Cancel job');
      await tapText(tester, 'Keep it running');
      expect(sent(server), isEmpty);
      await tapText(tester, 'Cancel job');
      await tapText(tester, 'Yes, cancel it');
      expect(sent(server), ['POST /v1/jobs/$jobId/cancel']);
      expect(inPanel('Cancelled'), findsOneWidget);
    });

    testWidgets('a refused action says why and reads the job again', (
      tester,
    ) async {
      var job = jobJson('running');
      final server = jobServer(job: () => job)
        ..on('POST /v1/jobs/$jobId/cancel', (o) {
          job = jobJson('succeeded');
          return Reply.problem(409, 'jobs.invalid_state');
        });
      await openJob(tester, server);
      await tapText(tester, 'Cancel job');
      await tapText(tester, 'Yes, cancel it');
      expect(find.textContaining('The job has moved on'), findsOneWidget);
      expect(inPanel('Finished'), findsOneWidget);
    });

    testWidgets('a viewer watches but cannot steer', (tester) async {
      await openJob(
        tester,
        jobServer(
          role: 'viewer',
          job: () => jobJson('waiting_for_approval', gate: 'outline'),
        ),
      );
      expect(find.text('Approve the outline?'), findsOneWidget);
      expect(find.text('Approve and continue'), findsNothing);
      expect(find.text('Decline'), findsNothing);
      expect(find.text('Cancel job'), findsNothing);
    });

    testWidgets('a refused stream is said, not retried', (tester) async {
      final events = FakeEvents()..status = 403;
      await openJob(
        tester,
        jobServer(job: () => jobJson('running')),
        events: events,
      );
      expect(find.textContaining('were refused'), findsOneWidget);
      expect(events.requests, hasLength(1));
    });

    testWidgets('a novel with no job says so', (tester) async {
      await openJob(tester, jobServer());
      expect(find.text('No jobs have run for this novel yet.'), findsOneWidget);
    });

    testWidgets('the overview links to the job that is working', (
      tester,
    ) async {
      await start(tester, jobServer(job: () => jobJson('running')));
      expect(find.text('A job is running: Writing'), findsOneWidget);
      await tapText(tester, 'Open job');
      expect(find.text('Writing job'), findsOneWidget);
    });
  });

  group('writing scenes', () {
    const generatePath = 'POST /v1/novels/$novelId/jobs/generate';

    Map<String, Object?> twoChapters() => {
      'chapters': [
        chapterJson(ordinal: 0, scenes: [sceneJson(0)]),
        chapterJson(ordinal: 1, scenes: [sceneJson(1, written: false)]),
      ],
    };

    FakeServer generateServer({Map<String, Object?>? info}) =>
        jobServer(outline: twoChapters(), info: info)
          ..on(generatePath, (o) => Reply(202, jobJson('queued')))
          ..reply(jobPath, Reply.ok(jobJson('queued')));

    Future<FakeServer> open(WidgetTester tester, [FakeServer? server]) async {
      final fake = server ?? generateServer();
      await start(tester, fake);
      await tapText(tester, 'Write scenes');
      return fake;
    }

    Map<Object?, Object?> posted(FakeServer server) =>
        server.requests.singleWhere((r) => r.method == 'POST').data as Map;

    testWidgets('is offered to an editor when there are chapters', (
      tester,
    ) async {
      await start(tester, generateServer());
      expect(find.text('Write scenes'), findsOneWidget);
      expect(find.text('Set up this novel'), findsNothing);
    });

    testWidgets('is not offered to a viewer', (tester) async {
      await start(tester, jobServer(role: 'viewer', outline: twoChapters()));
      expect(find.text('Write scenes'), findsNothing);
    });

    testWidgets('is not offered while a job is working', (tester) async {
      await start(
        tester,
        jobServer(job: () => jobJson('running'), outline: twoChapters()),
      );
      expect(find.text('Write scenes'), findsNothing);
    });

    testWidgets('by default writes everything on its own', (tester) async {
      final server = await open(tester);
      await tapText(tester, 'Start writing');
      final body = posted(server);
      expect(body['mode'], 'autonomous');
      expect(body['gates'], isEmpty);
      expect(body['force_editor'], isFalse);
      expect(body['chapters'], isNull);
      expect(body['budget_usd'], isNull);
      expect(find.text('Writing job'), findsOneWidget);
    });

    testWidgets('can write only the chosen chapters', (tester) async {
      final server = await open(tester);
      await tapText(tester, 'Write all chapters');
      expect(find.text('Chapter 1: 1 of 1 scenes written'), findsOneWidget);
      await tapText(tester, 'Start writing');
      expect(find.text('Choose at least one chapter.'), findsOneWidget);
      expect(sent(server), isEmpty);
      await tapText(tester, 'Chapter 2: 0 of 1 scenes written');
      await tapText(tester, 'Start writing');
      expect(posted(server)['chapters'], [2]);
    });

    testWidgets('can pause after scenes and chapters', (tester) async {
      final server = await open(tester);
      await tapText(tester, 'Pause for approval');
      await tapText(tester, 'Pause after each scene');
      await tapText(tester, 'Start writing');
      final body = posted(server);
      expect(body['mode'], 'gated');
      expect(body['gates'], ['scene', 'chapter']);
    });

    testWidgets('pausing needs a place to pause', (tester) async {
      final server = await open(tester);
      await tapText(tester, 'Pause for approval');
      await tapText(tester, 'Pause after each chapter');
      await tapText(tester, 'Start writing');
      expect(find.text('Choose when to pause.'), findsOneWidget);
      expect(sent(server), isEmpty);
    });

    testWidgets('pauses are not sent for another mode', (tester) async {
      final server = await open(tester);
      await tapText(tester, 'Pause for approval');
      await tapText(tester, 'Write together');
      expect(find.text('Pause after each chapter'), findsNothing);
      await tapText(tester, 'Start writing');
      final body = posted(server);
      expect(body['mode'], 'cowrite');
      expect(body['gates'], isEmpty);
    });

    testWidgets('sends the editor pass and the limit', (tester) async {
      final server = await open(tester);
      await tapText(
        tester,
        'Run the editor pass on every scene, even good ones',
      );
      await tester.enterText(find.byType(EditableText).last, '3');
      await tapText(tester, 'Start writing');
      final body = posted(server);
      expect(body['force_editor'], isTrue);
      expect(body['budget_usd'], '3');
    });

    testWidgets('with no model configured it cannot be started', (
      tester,
    ) async {
      await open(
        tester,
        generateServer(
          info: FakeServer.infoJson()..['models_configured'] = false,
        ),
      );
      expect(find.textContaining('no model configured'), findsOneWidget);
      expect(enabled(tester, 'Start writing'), isFalse);
    });

    testWidgets('a tier the server lacks is explained', (tester) async {
      final server = generateServer()
        ..on(
          generatePath,
          (o) => Reply.problem(422, 'settings.tier_unconfigured'),
        );
      await open(tester, server);
      await tapText(tester, 'Start writing');
      expect(find.textContaining('model tier the server'), findsOneWidget);
    });

    testWidgets('can be started from the job list', (tester) async {
      final server = jobServer(
        job: () => jobJson('succeeded'),
        outline: twoChapters(),
      );
      await openJob(tester, server);
      await tapText(tester, 'Write scenes');
      expect(find.text('Start writing'), findsOneWidget);
    });

    testWidgets('writing together leads to the editor at a scene', (
      tester,
    ) async {
      await openJob(
        tester,
        jobServer(
          job: () => jobJson('waiting_for_approval', gate: 'scene'),
          outline: twoChapters(),
        ),
      );
      await tapText(tester, 'Write or edit');
      expect(find.text('Choose a scene to write'), findsWidgets);
    });
  });

  group('the words for events', () {
    JobEvent event(String type, [Map<String, Object?> data = const {}]) =>
        JobEvent(id: 1, type: type, data: data);

    test('cover every type the server documents', () {
      final l10n = lookupAppLocalizations(const Locale('en'));
      expect(
        eventText(l10n, event('scene.edited', {'ordinal': 5, 'words': 7})),
        'Scene 5 revised by the editor: 7 words',
      );
      expect(
        eventText(
          l10n,
          event('scene.revised', {
            'ordinal': 1,
            'added': 2,
            'retracted': 1,
            'marked_stale': 3,
          }),
        ),
        'Scene 1 re-read: 2 facts added, 1 retracted, 3 later scenes to review',
      );
      expect(
        eventText(l10n, event('repair.proposed', {'ordinal': 2})),
        'A repair is proposed for scene 2',
      );
      expect(
        eventText(l10n, event('export.ready', {'format': 'epub'})),
        'The epub export is ready',
      );
      expect(eventText(l10n, event('something.new')), 'something.new');
    });

    test('are in Bangla when the app is', () {
      final l10n = lookupAppLocalizations(const Locale('bn'));
      expect(
        eventText(l10n, event('status', {'to': 'paused_for_budget'})),
        'এখন: থেমে আছে: খরচের সীমা',
      );
    });
  });
}
