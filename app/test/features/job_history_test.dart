import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/features/jobs/job_history.dart';
import 'package:novelist_app/features/jobs/job_panel.dart';

import '../support/app_harness.dart';
import '../support/fake_events.dart';
import '../support/fake_server.dart';
import '../support/novel_fixtures.dart';

const signedIn = {
  'servers.profiles':
      '[{"id":"p1","name":"Home","url":"http://localhost:8000"}]',
  'servers.active': 'p1',
};

const listPath = 'GET /v1/novels/$novelId/jobs';
const older = '66666666-6666-4666-8666-666666666666';
const oldest = '77777777-7777-4777-8777-777777777777';

Map<String, Object?> at(
  String id,
  String status, {
  String kind = 'generate',
  String? errorCode,
  String when = '2026-12-10T08:30:00Z',
}) => jobJson(status, kind: kind, errorCode: errorCode)
  ..['id'] = id
  ..['created_at'] = when;

FakeServer historyServer({List<Map<String, Object?>>? jobs, String? next}) {
  final list =
      jobs ??
      [
        at(jobId, 'running', when: '2026-12-16T10:00:00Z'),
        at(older, 'failed', errorCode: 'llm.request_failed', kind: 'setup'),
      ];
  final server = novelServer(jobs: list)
    ..on(listPath, (o) {
      if (o.queryParameters['cursor'] == null) {
        return Reply.ok({'items': list, 'next_cursor': next});
      }
      return Reply.ok(page([at(oldest, 'succeeded', kind: 'export')]));
    });
  for (final job in [...list, at(oldest, 'succeeded', kind: 'export')]) {
    final id = job['id']! as String;
    server
      ..reply('GET /v1/jobs/$id', Reply.ok(job))
      ..reply('GET /v1/jobs/$id/usage', Reply.ok(jobUsageJson()));
  }
  return server;
}

Future<void> openJobs(
  WidgetTester tester,
  FakeServer server, {
  Size size = const Size(1400, 1400),
  FakeEvents? events,
}) async {
  await pumpApp(
    tester,
    server: server,
    events: events,
    prefs: signedIn,
    tokens: const {'p1': 'nvl_good'},
    size: size,
  );
  await tester.tap(find.text('The Lighthouse').first);
  await tester.pumpAndSettle();
  // The section row scrolls when the window is narrow.
  await tester.ensureVisible(find.text('Jobs').last);
  await tester.tap(find.text('Jobs').last);
  await tester.pumpAndSettle();
}

Finder inList(String text) => find.descendant(
  of: find.byType(JobHistoryList),
  matching: find.textContaining(text),
);

Finder inPanel(String text) => find.descendant(
  of: find.byType(JobPanel),
  matching: find.textContaining(text),
);

void main() {
  testWidgets('lists every job with its status, date and error', (
    tester,
  ) async {
    await openJobs(tester, historyServer());
    expect(inList('Writing'), findsOneWidget);
    expect(inList('Setup'), findsOneWidget);
    expect(inList('Running'), findsOneWidget);
    expect(inList('Failed'), findsOneWidget);
    expect(inList('no fallback could answer'), findsOneWidget);
    expect(inList('Dec 10, 2026'), findsOneWidget);
    // The newest job is the one shown.
    expect(inPanel('Writing job'), findsOneWidget);
  });

  testWidgets('choosing a job shows it', (tester) async {
    await openJobs(tester, historyServer());
    await tester.tap(inList('Setup'));
    await tester.pumpAndSettle();
    expect(inPanel('Setup job'), findsOneWidget);
    expect(inPanel('no fallback could answer'), findsOneWidget);
    expect(inPanel('Resume job'), findsOneWidget);
  });

  testWidgets('loads older jobs a page at a time', (tester) async {
    final server = historyServer(next: older);
    await openJobs(tester, server);
    expect(inList('Export'), findsNothing);
    await tester.tap(inList('Load more'));
    await tester.pumpAndSettle();
    expect(inList('Export'), findsOneWidget);
    expect(inList('Load more'), findsNothing);
    final asked = server.requests.where(
      (r) => r.queryParameters['cursor'] == older,
    );
    expect(asked, hasLength(1));
  });

  testWidgets('a page that fails keeps what was read and can be retried', (
    tester,
  ) async {
    var fail = true;
    final server = historyServer(next: older);
    final working = server.routes[listPath]!;
    server.on(listPath, (o) {
      if (o.queryParameters['cursor'] != null && fail) {
        return Reply.problem(500, 'internal.error');
      }
      return working(o);
    });
    await openJobs(tester, server);
    await tester.tap(inList('Load more'));
    await tester.pumpAndSettle();
    expect(inList('The server had a problem'), findsOneWidget);
    expect(inList('Writing'), findsOneWidget);
    fail = false;
    await tester.tap(inList('Load more'));
    await tester.pumpAndSettle();
    expect(inList('Export'), findsOneWidget);
  });

  testWidgets('on a narrow window the list is behind a button', (tester) async {
    await openJobs(tester, historyServer(), size: const Size(700, 1400));
    expect(find.byType(JobHistoryList), findsNothing);
    await tester.tap(find.text('All jobs'));
    await tester.pumpAndSettle();
    expect(find.byType(JobPanel), findsNothing);
    await tester.tap(inList('Setup'));
    await tester.pumpAndSettle();
    expect(find.byType(JobHistoryList), findsNothing);
    expect(inPanel('Setup job'), findsOneWidget);
  });

  testWidgets('the list follows the job that is watched', (tester) async {
    final jobs = [at(jobId, 'running', when: '2026-12-16T10:00:00Z')];
    final server = historyServer(jobs: jobs);
    final events = FakeEvents();
    await openJobs(tester, server, events: events);
    expect(inList('Running'), findsOneWidget);
    jobs[0] = at(jobId, 'succeeded', when: '2026-12-16T10:00:00Z');
    server.reply('GET /v1/jobs/$jobId', Reply.ok(jobs[0]));
    events.push('status', {'from': 'running', 'to': 'succeeded'});
    await tester.pumpAndSettle();
    expect(inList('Finished'), findsOneWidget);
    expect(inList('Running'), findsNothing);
  });

  testWidgets('dates are written in the language of the app', (tester) async {
    await pumpApp(
      tester,
      server: historyServer(),
      prefs: {...signedIn, 'ui.locale': 'bangla'},
      tokens: const {'p1': 'nvl_good'},
      size: const Size(1400, 1400),
    );
    await tester.tap(find.text('The Lighthouse').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('কাজ').last);
    await tester.pumpAndSettle();
    expect(inList('ডিসে, ২০২৬'), findsWidgets);
    expect(inList('শুরু'), findsWidgets);
  });
}
