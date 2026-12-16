import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/core/format.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show ShadButton, ShadSelect;

import '../support/app_harness.dart';
import '../support/fake_server.dart';
import '../support/novel_fixtures.dart';

const signedIn = {
  'servers.profiles':
      '[{"id":"p1","name":"Home","url":"http://localhost:8000"}]',
  'servers.active': 'p1',
};

const settingsGet = 'GET /v1/novels/$novelId/settings';
const settingsPut = 'PUT /v1/novels/$novelId/settings';

const defaults = {
  'architect': 'premium',
  'novelist': 'premium',
  'summarizer': 'economy',
};

Map<String, Object?> settingsJson({
  String? budget = '5.000000',
  Map<String, String> tiers = const {},
  List<String>? configured = const ['economy', 'premium'],
  int version = 3,
}) => {
  'usd_budget': budget,
  'role_tiers': tiers,
  'version': version,
  'defaults': defaults,
  'configured_tiers': configured,
};

Map<String, Object?> fullUsage({String total = '1.250000'}) =>
    usageJson(total: total, budget: '5.000000', remaining: '3.750000')
      ..['roles'] = [
        {
          'role': 'novelist',
          'calls': 4,
          'settled_usd': '1.000000',
          'in_flight_usd': '0',
          'unresolved_usd': '0',
          'input_tokens': 12000,
          'output_tokens': 3400,
        },
        {
          'role': 'impact_checker',
          'calls': 1,
          'settled_usd': '0.250000',
          'in_flight_usd': '0',
          'unresolved_usd': '0',
          'input_tokens': 900,
          'output_tokens': 100,
        },
      ];

FakeServer spendServer({
  String role = 'owner',
  Map<String, Object?>? settings,
  Map<String, Object?>? usage,
}) =>
    novelServer(
        role: role,
        usage: usage ?? fullUsage(),
        // Below owner, a token reaches a novel by a grant on it.
        grants: role == 'owner' ? const {} : {novelId: role},
      )
      ..reply(settingsGet, Reply.ok(settings ?? settingsJson()))
      ..on(settingsPut, (o) => Reply.ok(settings ?? settingsJson(version: 4)))
      ..reply(
        'GET /v1/models',
        Reply.ok({
          'configured': true,
          'tiers': [
            {
              'tier': 'premium',
              'models': ['anthropic/claude-sonnet-5-5'],
            },
          ],
          'defaults': defaults,
        }),
      );

Future<void> openSpend(WidgetTester tester, FakeServer server) async {
  await pumpApp(
    tester,
    server: server,
    prefs: signedIn,
    tokens: const {'p1': 'nvl_good'},
    size: const Size(1300, 2400),
  );
  await tester.tap(find.text('The Lighthouse').first);
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Spend and models'));
  await tester.tap(find.text('Spend and models'));
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label).last);
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Finder select(String role) => find.byKey(ValueKey('tier-$role'));

Future<void> choose(WidgetTester tester, String role, String option) async {
  await tester.tap(select(role));
  await tester.pumpAndSettle();
  await tapText(tester, option);
}

Finder capField() => find.byType(EditableText).first;

Map<Object?, Object?> saved(FakeServer server) =>
    server.requests.singleWhere((r) => r.method == 'PUT').data as Map;

void main() {
  group('spending', () {
    testWidgets('is shown with the cap and by role', (tester) async {
      await openSpend(tester, spendServer());
      expect(find.text('\$1.25'), findsNWidgets(2), reason: 'total and billed');
      expect(find.text('\$3.75'), findsOneWidget);
      expect(find.text('Novelist'), findsWidgets);
      expect(find.text('Impact checker'), findsOneWidget);
      expect(
        find.text('4 calls, 12,000 tokens in, 3,400 tokens out'),
        findsOneWidget,
      );
    });

    testWidgets('is not offered to a viewer', (tester) async {
      final server = spendServer(role: 'viewer');
      await pumpApp(
        tester,
        server: server,
        prefs: signedIn,
        tokens: const {'p1': 'nvl_good'},
      );
      await tester.tap(find.text('The Lighthouse').first);
      await tester.pumpAndSettle();
      expect(find.text('Spend and models'), findsNothing);
    });

    testWidgets('an owner sees the models behind a tier', (tester) async {
      await openSpend(tester, spendServer());
      expect(find.text('Premium: anthropic/claude-sonnet-5-5'), findsOneWidget);
    });

    testWidgets('an editor reads the settings and cannot change them', (
      tester,
    ) async {
      final server = spendServer(role: 'editor');
      await openSpend(tester, server);
      expect(find.textContaining('Only an owner'), findsOneWidget);
      expect(find.text('Save changes'), findsNothing);
      expect(
        tester.widget<ShadSelect<String>>(select('novelist')).enabled,
        isFalse,
      );
      expect(
        server.requests.where((r) => r.path == '/v1/models'),
        isEmpty,
        reason: 'only the server owner may ask',
      );
    });
  });

  group('the settings', () {
    testWidgets('are saved with the version read and only the overrides', (
      tester,
    ) async {
      final server = spendServer();
      await openSpend(tester, server);
      // The cap reads as it was typed, not with the server's six decimals.
      expect(tester.widget<EditableText>(capField()).controller.text, '5');
      await tester.enterText(capField(), '7.5');
      await choose(tester, 'novelist', 'Economy');
      await tapText(tester, 'Save changes');
      final put = server.requests.singleWhere((r) => r.method == 'PUT');
      expect(put.headers['If-Match'], '"3"');
      expect(saved(server)['usd_budget'], '7.5');
      expect(saved(server)['role_tiers'], {'novelist': 'economy'});
    });

    testWidgets('an empty cap removes it', (tester) async {
      final server = spendServer(
        settings: settingsJson(tiers: {'architect': 'economy'}),
      );
      await openSpend(tester, server);
      await tester.enterText(capField(), '');
      await choose(tester, 'architect', 'Default (Premium)');
      await tapText(tester, 'Save changes');
      expect(saved(server)['usd_budget'], isNull);
      expect(saved(server)['role_tiers'], isEmpty);
    });

    testWidgets('an invalid cap is not sent', (tester) async {
      final server = spendServer();
      await openSpend(tester, server);
      await tester.enterText(capField(), '1000000');
      await tester.pumpAndSettle();
      expect(find.textContaining('Enter an amount like 5'), findsOneWidget);
      expect(
        tester
            .widget<ShadButton>(
              find.ancestor(
                of: find.text('Save changes'),
                matching: find.byType(ShadButton),
              ),
            )
            .onPressed,
        isNull,
      );
    });

    testWidgets('a cap below what was spent is explained', (tester) async {
      await openSpend(tester, spendServer());
      await tester.enterText(capField(), '1');
      await tester.pumpAndSettle();
      expect(
        find.text('\$1.25 is already counted, so this cap stops all new work.'),
        findsOneWidget,
      );
    });

    testWidgets('a tier the server lacks is warned about', (tester) async {
      await openSpend(
        tester,
        spendServer(settings: settingsJson(configured: ['premium'])),
      );
      expect(
        find.textContaining('jobs would fail: Summarizer.'),
        findsOneWidget,
      );
    });

    testWidgets('no warning when the server cannot tell', (tester) async {
      await openSpend(
        tester,
        spendServer(settings: settingsJson(configured: null)),
      );
      expect(find.textContaining('jobs would fail'), findsNothing);
    });

    testWidgets('a stale save is explained and can be reloaded', (
      tester,
    ) async {
      final server = spendServer()
        ..on(
          settingsPut,
          (o) => Reply.problem(412, 'manuscript.stale_version'),
        );
      await openSpend(tester, server);
      await tapText(tester, 'Save changes');
      expect(find.textContaining('Someone changed this'), findsOneWidget);
      final before = server.requests
          .where((r) => r.path.endsWith('/settings') && r.method == 'GET')
          .length;
      await tapText(tester, 'Try again');
      expect(
        server.requests
            .where((r) => r.path.endsWith('/settings') && r.method == 'GET')
            .length,
        before + 1,
      );
    });
  });

  test('a novel cap follows the API pattern', () {
    for (final good in ['1', '0.000001', '999999.999999', '1000.5']) {
      expect(isValidNovelCap(good), isTrue, reason: good);
    }
    for (final bad in ['0', '1000000', '-1', '1.1234567', '1,5', '']) {
      expect(isValidNovelCap(bad), isFalse, reason: bad);
    }
  });
}
