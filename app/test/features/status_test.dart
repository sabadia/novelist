import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/core/router.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show ShadButton;

import '../support/app_harness.dart';
import '../support/fake_server.dart';
import '../support/fonts.dart';
import '../support/novel_fixtures.dart';

const signedIn = {
  'servers.profiles':
      '[{"id":"p1","name":"Home","url":"http://localhost:8000"}]',
  'servers.active': 'p1',
};

Map<String, Object?> workerJson({
  bool alive = true,
  int queued = 2,
  int running = 1,
}) => {
  'alive': alive,
  'alive_within_seconds': 30,
  'queued_jobs': queued,
  'running_jobs': running,
  'workers': alive
      ? [
          {
            'id': 'host-ab12',
            'version': '1.2.0',
            'started_at': '2026-12-17T08:00:00Z',
            'beat_at': '2026-12-17T09:00:00Z',
          },
        ]
      : <Object?>[],
};

FakeServer statusServer({
  String role = 'owner',
  bool alive = true,
  bool? modelsConfigured = true,
}) {
  final info = FakeServer.infoJson()..['models_configured'] = modelsConfigured;
  info['config_version'] = 7;
  return novelServer(role: role)
    ..reply('GET /v1/info', Reply.ok(info))
    ..on(
      'GET /v1/admin/worker',
      (o) => role == 'owner'
          ? Reply.ok(workerJson(alive: alive))
          : Reply.problem(403, 'auth.forbidden'),
    )
    ..on(
      'GET /v1/admin/secret-store',
      (o) => Reply.ok({
        'configured': true,
        'stored_keys': 1,
        'unreadable_keys': 0,
      }),
    );
}

Future<void> openStatus(WidgetTester tester, FakeServer server) async {
  final container = await pumpApp(
    tester,
    server: server,
    prefs: signedIn,
    tokens: const {'p1': 'nvl_good'},
    size: const Size(1400, 2000),
  );
  container.read(routerProvider).go('/admin/status');
  await tester.pumpAndSettle();
}

int workerReads(FakeServer s) =>
    s.requests.where((r) => r.path == '/v1/admin/worker').length;

void main() {
  setUpAll(loadAppFonts);

  testWidgets('the status page shows the workers, the queue and the models', (
    tester,
  ) async {
    await openStatus(tester, statusServer());
    expect(find.textContaining('host-ab12: version 1.2.0'), findsOneWidget);
    expect(find.text('2 waiting, 1 running'), findsOneWidget);
    expect(find.text('At least one tier is configured.'), findsOneWidget);
    expect(find.text('Configuration version 7'), findsOneWidget);
    expect(find.textContaining('No worker is running'), findsNothing);
  });

  testWidgets('the status page says when no worker has reported', (
    tester,
  ) async {
    await openStatus(tester, statusServer(alive: false));
    expect(
      find.textContaining('No worker has reported in the last 30 seconds'),
      findsOneWidget,
    );
    expect(find.textContaining('host-ab12'), findsNothing);
  });

  testWidgets(
    'no configured tier is said plainly, and an unknown answer is not guessed',
    (tester) async {
      await openStatus(tester, statusServer(modelsConfigured: false));
      expect(
        find.text('No tier is configured, so a job would fail.'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
      await openStatus(tester, statusServer(modelsConfigured: null));
      expect(find.text('This server cannot say.'), findsWidgets);
    },
  );

  testWidgets('an owner is warned on every page when no worker runs', (
    tester,
  ) async {
    final server = statusServer(alive: false);
    await pumpApp(
      tester,
      server: server,
      prefs: signedIn,
      tokens: const {'p1': 'nvl_good'},
      size: const Size(1400, 2000),
    );
    expect(
      find.text('No worker is running, so jobs you start will wait.'),
      findsOneWidget,
    );
    expect(find.text('Set up models'), findsNothing);
    await tester.tap(find.widgetWithText(ShadButton, 'Open status'));
    await tester.pumpAndSettle();
    expect(find.text('Workers'), findsOneWidget);
    expect(
      find.text('No worker is running, so jobs you start will wait.'),
      findsNothing,
      reason: 'not repeated on the page that says it',
    );
  });

  testWidgets(
    'an owner is warned when no model is configured, with the way to fix it',
    (tester) async {
      final container = await pumpApp(
        tester,
        server: statusServer(modelsConfigured: false),
        prefs: signedIn,
        tokens: const {'p1': 'nvl_good'},
        size: const Size(1400, 2000),
      );
      expect(
        find.text('No model is configured, so jobs would fail.'),
        findsOneWidget,
      );
      expect(find.text('Open status'), findsNothing);
      await tester.tap(find.widgetWithText(ShadButton, 'Set up models'));
      await tester.pumpAndSettle();
      final router = container.read(routerProvider);
      expect(router.routeInformationProvider.value.uri.path, '/admin/models');
    },
  );

  testWidgets('a healthy server shows no banner', (tester) async {
    await pumpApp(
      tester,
      server: statusServer(),
      prefs: signedIn,
      tokens: const {'p1': 'nvl_good'},
      size: const Size(1400, 2000),
    );
    expect(find.textContaining('jobs you start will wait'), findsNothing);
    expect(find.textContaining('jobs would fail'), findsNothing);
    expect(find.text('Check again'), findsNothing, reason: 'no banner at all');
  });

  testWidgets('someone who is not an owner is told nothing they cannot fix', (
    tester,
  ) async {
    final server = statusServer(
      role: 'editor',
      alive: false,
      modelsConfigured: false,
    );
    await pumpApp(
      tester,
      server: server,
      prefs: signedIn,
      tokens: const {'p1': 'nvl_good'},
      size: const Size(1400, 2000),
    );
    expect(find.textContaining('jobs you start will wait'), findsNothing);
    expect(find.textContaining('jobs would fail'), findsNothing);
  });

  testWidgets('"Check again" asks the server again', (tester) async {
    final server = statusServer(alive: false);
    await pumpApp(
      tester,
      server: server,
      prefs: signedIn,
      tokens: const {'p1': 'nvl_good'},
      size: const Size(1400, 2000),
    );
    final before = workerReads(server);
    await tester.tap(find.widgetWithText(ShadButton, 'Check again'));
    await tester.pumpAndSettle();
    expect(workerReads(server), greaterThan(before));
  });

  testWidgets('the banner fits a phone', (tester) async {
    await pumpApp(
      tester,
      server: statusServer(alive: false, modelsConfigured: false),
      prefs: signedIn,
      tokens: const {'p1': 'nvl_good'},
      size: const Size(360, 780),
    );
    expect(find.text('Open status'), findsOneWidget);
    expect(find.text('Set up models'), findsOneWidget);
  });
}
