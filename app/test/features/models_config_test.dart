import 'dart:convert';

import 'package:dio/dio.dart' show RequestOptions;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/features/admin/limits_page.dart';
import 'package:novelist_app/features/admin/models_draft.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show ShadButton, ShadDialog;

import '../support/app_harness.dart';
import '../support/fake_server.dart';
import '../support/fonts.dart';
import '../support/novel_fixtures.dart';

const signedIn = {
  'servers.profiles':
      '[{"id":"p1","name":"Home","url":"http://localhost:8000"}]',
  'servers.active': 'p1',
};

const gateway = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1';

Map<String, Object?> provider(String id, String name) => {
  'id': id,
  'name': name,
  'provider': 'openai-compatible',
  'base_url': 'https://gateway.example/v1',
  'has_key': true,
  'key_readable': true,
  'version': 1,
};

Map<String, Object?> entry(
  String model, {
  Map<String, Object?> more = const {},
}) => {
  'provider_id': gateway,
  'model': model,
  'price_ref': 'anthropic:claude-haiku-5-5',
  ...more,
};

Map<String, Object?> savedConfig() => {
  'tiers': {
    'premium': [entry('big'), entry('big-backup')],
    'economy': [entry('small')],
  },
};

FakeServer modelsServer({
  String source = 'database',
  int version = 3,
  Map<String, Object?>? models,
  bool adult = false,
  Reply Function(RequestOptions)? onPut,
  Reply Function(RequestOptions)? onCheck,
}) {
  return novelServer()
    ..reply(
      'GET /v1/info',
      Reply.ok(
        FakeServer.infoJson(
          features: {
            'pairing': true,
            'worker_status': true,
            'adult_content': adult,
          },
        ),
      ),
    )
    ..on(
      'GET /v1/admin/models',
      (o) => Reply.ok({
        'source': source,
        'version': version,
        'models': source == 'database' ? (models ?? savedConfig()) : null,
      }),
    )
    ..on(
      'GET /v1/admin/providers',
      (o) => Reply.ok({
        'items': [provider(gateway, 'main gateway')],
      }),
    )
    ..on(
      'PUT /v1/admin/models',
      onPut ??
          (o) => Reply.ok({
            'source': 'database',
            'version': version + 1,
            'models': o.data,
          }),
    )
    ..on(
      'POST /v1/admin/config/validate',
      onCheck ?? (o) => Reply.ok({'ok': true, 'issues': <Object?>[]}),
    )
    ..on('DELETE /v1/admin/models', (o) => const Reply(204))
    ..on(
      'POST /v1/admin/models/import',
      (o) => Reply.ok({
        'models': savedConfig(),
        'version': 1,
        'connections_created': 1,
        'connections_reused': 2,
        'keys_stored': 1,
        'notes': [
          'No key stored for local: the variable is not set (OLLAMA_KEY).',
        ],
      }),
    )
    ..on(
      'GET /v1/admin/system',
      (o) => Reply.ok({
        'settings': {
          'rate_limit_per_minute': 600,
          'auth_failures_per_minute': 30,
        },
        'version': 2,
        'source': 'database',
      }),
    )
    ..on(
      'PUT /v1/admin/system',
      (o) => Reply.ok({'settings': o.data, 'version': 3, 'source': 'database'}),
    );
}

Future<void> open(
  WidgetTester tester,
  FakeServer server,
  String section, {
  Size size = const Size(1400, 4000),
}) async {
  await pumpApp(
    tester,
    server: server,
    prefs: signedIn,
    tokens: const {'p1': 'nvl_good'},
    size: size,
  );
  await tester.tap(find.text('Admin').first);
  await tester.pumpAndSettle();
  await tester.tap(find.text(section));
  await tester.pumpAndSettle();
}

Future<void> tapButton(
  WidgetTester tester,
  String label, {
  int index = 0,
}) async {
  final finder = find.widgetWithText(ShadButton, label).at(index);
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
  // Let the timers a finished request leaves (a refreshed list, a toast) run out.
  await tester.pump(const Duration(seconds: 1));
}

/// The text field that holds [text] right now.
Finder field(String text) => find.byWidgetPredicate(
  (w) => w is EditableText && w.controller.text == text,
);

List<RequestOptions> puts(FakeServer s) => [
  for (final r in s.requests)
    if (r.method == 'PUT' && r.path == '/v1/admin/models') r,
];

List<String> sent(FakeServer server) => [
  for (final r in server.requests)
    if (r.method != 'GET') '${r.method} ${r.path}',
];

void main() {
  setUpAll(loadAppFonts);

  group('the draft', () {
    test('formats the server would refuse are found without asking', () {
      expect(EntryDraft(providerId: 'a', model: 'ok').problems(), isEmpty);
      expect(EntryDraft(model: 'ok').problems(), {EntryProblem.connection});
      expect(EntryDraft(providerId: 'a', model: 'two words').problems(), {
        EntryProblem.modelName,
      });
      expect(EntryDraft(providerId: 'a').problems(), {EntryProblem.modelName});
      expect(
        EntryDraft(providerId: 'a', model: 'm', priceRef: 'nocolon').problems(),
        {EntryProblem.priceRef},
      );
      expect(
        EntryDraft(providerId: 'a', model: 'm', priceRef: 'p:m').problems(),
        isEmpty,
      );
      expect(
        EntryDraft(providerId: 'a', model: 'm', rateIn: '1.5').problems(),
        {EntryProblem.bothRates},
      );
      expect(
        EntryDraft(
          providerId: 'a',
          model: 'm',
          rateIn: '1.5',
          rateOut: '4',
        ).problems(),
        isEmpty,
      );
      for (final bad in ['-1', '1.1234567', '1000000', 'x', '01']) {
        expect(
          EntryDraft(
            providerId: 'a',
            model: 'm',
            rateIn: bad,
            rateOut: '1',
          ).problems(),
          {EntryProblem.rate},
          reason: bad,
        );
      }
      for (final bad in ['0', '1.5', '0.0', 'half']) {
        expect(EntryDraft(providerId: 'a', model: 'm', batch: bad).problems(), {
          EntryProblem.batch,
        }, reason: bad);
      }
      expect(
        EntryDraft(providerId: 'a', model: 'm', batch: '0.5').problems(),
        isEmpty,
      );
      expect(
        EmbeddingDraft(providerId: 'a', model: 'e', dimension: '0').problems(),
        {EntryProblem.dimension},
      );
    });

    test('a saved configuration comes back out exactly as it went in', () {
      final server = modelsServer();
      expect(server, isNotNull);
      final draft = ModelsDraft(
        tiers: {
          for (final t in tierOrder) t: <EntryDraft>[],
          'premium': [
            EntryDraft(
              providerId: 'a',
              model: 'm',
              rateIn: '1',
              rateOut: '2',
              prompted: true,
            ),
          ],
        },
        classifier: EntryDraft(providerId: 'a', model: 'c'),
      );
      final config = draft.toConfig();
      expect(
        config.tiers!['premium']!.single.structuredOutput!.name,
        'prompted',
      );
      expect(
        config.tiers!.containsKey('economy'),
        isFalse,
        reason: 'an empty tier is not sent',
      );
      expect(
        config.classifier!.uncensored,
        isTrue,
        reason: 'the classifier is always allowed',
      );
      final again = ModelsDraft.from(config);
      expect(again.tiers['premium']!.single.rateIn, '1');
      expect(again.tiers['premium']!.single.prompted, isTrue);
    });
  });

  testWidgets('shows what is saved, tier by tier, with fallbacks in order', (
    tester,
  ) async {
    await open(tester, modelsServer(), 'Models');
    expect(find.textContaining('Saved on this server'), findsOneWidget);
    expect(find.text('Tried first'), findsNWidgets(2)); // premium and economy
    expect(find.text('Fallback 1'), findsOneWidget);
    expect(
      find.text('No model: this tier is not configured.'),
      findsNWidgets(2),
    );
    expect(find.text('big'), findsOneWidget);
    expect(find.text('main gateway'), findsWidgets);
  });

  testWidgets('says where the models come from when they are not saved', (
    tester,
  ) async {
    await open(tester, modelsServer(source: 'file', version: 0), 'Models');
    expect(
      find.textContaining("Read from the server's models file"),
      findsOneWidget,
    );
    expect(find.text('Import the models file'), findsOneWidget);
    expect(find.text('Use the models file again'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await open(tester, modelsServer(source: 'none', version: 0), 'Models');
    expect(find.textContaining('Nothing is configured yet'), findsOneWidget);
    expect(find.text('Import the models file'), findsNothing);
  });

  testWidgets('a change is sent whole, against the version last read', (
    tester,
  ) async {
    final server = modelsServer();
    await open(tester, server, 'Models');
    expect(find.text('Unsaved changes'), findsNothing);
    await tester.enterText(field('small'), 'small-v2');
    await tester.pumpAndSettle();
    expect(find.text('Unsaved changes'), findsOneWidget);
    await tapButton(tester, 'Save');
    final put = puts(server).single;
    expect(put.headers['If-Match'], '"3"');
    final tiers = (put.data as Map)['tiers'] as Map;
    expect((tiers['economy'] as List).single['model'], 'small-v2');
    expect((tiers['premium'] as List).length, 2);
    expect(
      find.text('Saved. Jobs that start from now on use it.'),
      findsOneWidget,
    );
  });

  testWidgets('a badly formed field is not sent, and says what is wrong', (
    tester,
  ) async {
    final server = modelsServer();
    await open(tester, server, 'Models');
    await tester.enterText(field('small'), 'two words');
    await tester.pumpAndSettle();
    await tapButton(tester, 'Save');
    expect(
      find.text('A name without spaces, up to 200 characters.'),
      findsOneWidget,
    );
    expect(puts(server), isEmpty);
    await tapButton(tester, 'Check');
    expect(sent(server), isEmpty);
    expect(
      server.requests.where((r) => r.path == '/v1/admin/config/validate'),
      isEmpty,
    );
  });

  testWidgets('a model can be added to a tier, moved and removed', (
    tester,
  ) async {
    final server = modelsServer();
    await open(tester, server, 'Models');
    await tapButton(tester, 'Move down'); // premium: big -> after big-backup
    await tapButton(tester, 'Remove', index: 1); // remove the one now second
    await tapButton(tester, 'Save');
    final tiers = (puts(server).single.data as Map)['tiers'] as Map;
    expect(
      [for (final e in tiers['premium'] as List) e['model']],
      ['big-backup'],
    );
  });

  testWidgets('a new entry needs a connection and a model before it is sent', (
    tester,
  ) async {
    final server = modelsServer();
    await open(tester, server, 'Models');
    await tapButton(tester, 'Add a model', index: 1); // standard
    await tapButton(tester, 'Save');
    expect(find.text('Pick a connection.'), findsOneWidget);
    expect(puts(server), isEmpty);
  });

  testWidgets('the server\'s check is shown with its severity and place', (
    tester,
  ) async {
    final server = modelsServer(
      onCheck: (o) => Reply.ok({
        'ok': false,
        'issues': [
          {
            'code': 'model.unpriced',
            'severity': 'error',
            'path': 'tiers.economy[0].model',
            'message': 'Requests would be refused.',
          },
          {
            'code': 'chain.no_fallback',
            'severity': 'warning',
            'path': 'tiers.premium',
            'message': 'One connection only.',
          },
        ],
      }),
    );
    await open(tester, server, 'Models');
    await tapButton(tester, 'Check');
    expect(find.text('tiers.economy[0].model'), findsOneWidget);
    expect(find.text('Requests would be refused.'), findsOneWidget);
    expect(find.text('Error'), findsOneWidget);
    expect(find.text('Warning'), findsOneWidget);
    expect(
      find.text('It cannot be saved until the errors are fixed.'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<ShadButton>(find.widgetWithText(ShadButton, 'Save'))
          .onPressed,
      isNull,
    );
    final body =
        server.requests
                .singleWhere((r) => r.path == '/v1/admin/config/validate')
                .data
            as Map;
    expect((body['models'] as Map)['tiers'], isNotNull);
  });

  testWidgets('a refused save shows the findings and keeps the edits', (
    tester,
  ) async {
    final server = modelsServer(
      onPut: (o) => Reply.problem(
        409,
        'config.invalid',
        more: {
          'issues': [
            {
              'code': 'tier.unconfigured',
              'severity': 'error',
              'path': 'tiers.economy',
              'message': 'No model for economy.',
            },
          ],
        },
      ),
    );
    await open(tester, server, 'Models');
    await tester.enterText(field('small'), 'edited');
    await tester.pumpAndSettle();
    await tapButton(tester, 'Save');
    expect(
      find.textContaining('cannot work, so it was not saved'),
      findsOneWidget,
    );
    expect(find.text('No model for economy.'), findsOneWidget);
    expect(field('edited'), findsOneWidget);
    expect(find.text('Unsaved changes'), findsOneWidget);
  });

  testWidgets('discarding restores what is saved', (tester) async {
    await open(tester, modelsServer(), 'Models');
    await tester.enterText(field('small'), 'edited');
    await tester.pumpAndSettle();
    await tapButton(tester, 'Discard changes');
    expect(field('small'), findsOneWidget);
    expect(find.text('Unsaved changes'), findsNothing);
  });

  testWidgets('going back to the models file asks first', (tester) async {
    final server = modelsServer();
    await open(tester, server, 'Models');
    await tapButton(tester, 'Use the models file again');
    await tapButton(tester, 'Cancel');
    expect(sent(server), isEmpty);
    await tapButton(tester, 'Use the models file again');
    await tester.tap(
      find.descendant(
        of: find.byType(ShadDialog),
        matching: find.widgetWithText(ShadButton, 'Use the models file again'),
      ),
    );
    await tester.pumpAndSettle();
    expect(sent(server), ['DELETE /v1/admin/models']);
  });

  testWidgets('the models file is imported, with what could not be stored', (
    tester,
  ) async {
    final server = modelsServer(source: 'file', version: 0);
    await open(tester, server, 'Models');
    await tapButton(tester, 'Import the models file');
    expect(sent(server), ['POST /v1/admin/models/import']);
    expect(
      find.textContaining('1 new and 2 existing connections, 1 keys stored'),
      findsOneWidget,
    );
    expect(find.textContaining('OLLAMA_KEY'), findsOneWidget);
  });

  testWidgets(
    'the explicit-fiction statement shows only where the server has it',
    (tester) async {
      await open(tester, modelsServer(), 'Models');
      expect(
        find.textContaining('Allowed to write explicit fiction'),
        findsNothing,
      );
      await tester.pumpWidget(const SizedBox());
      await open(tester, modelsServer(adult: true), 'Models');
      expect(
        find.textContaining('Allowed to write explicit fiction'),
        findsWidgets,
      );
    },
  );

  testWidgets('an embedding model and a classifier can be added', (
    tester,
  ) async {
    final server = modelsServer();
    await open(tester, server, 'Models');
    await tapButton(tester, 'Add an embedding model');
    await tapButton(tester, 'Add a classifier');
    await tapButton(tester, 'Save');
    expect(find.text('Pick a connection.'), findsNWidgets(2));
    expect(puts(server), isEmpty);
  });

  testWidgets('the limits are saved with the version read, after a check', (
    tester,
  ) async {
    final server = modelsServer();
    await open(tester, server, 'Limits');
    expect(field('600'), findsOneWidget);
    await tester.enterText(field('600'), '120');
    await tester.pumpAndSettle();
    await tapButton(tester, 'Save');
    final put = server.requests.singleWhere(
      (r) => r.method == 'PUT' && r.path == '/v1/admin/system',
    );
    expect(put.headers['If-Match'], '"2"');
    expect(jsonEncode(put.data), contains('"rate_limit_per_minute":120'));
    expect(find.text('Saved. It applies now.'), findsOneWidget);
  });

  testWidgets('a limit that is not a whole number in range is not sent', (
    tester,
  ) async {
    final server = modelsServer();
    await open(tester, server, 'Limits');
    for (final bad in ['-1', '1000001', 'many', '1.5', '']) {
      await tester.enterText(field('600').first, bad);
      await tester.pumpAndSettle();
      await tapButton(tester, 'Save');
      expect(
        find.text('A whole number from 0 to 1,000,000.'),
        findsOneWidget,
        reason: bad,
      );
      expect(sent(server), isEmpty, reason: bad);
      await tester.enterText(find.byKey(const ValueKey('rate')).first, '600');
    }
    expect(parseLimit('0'), 0);
    expect(parseLimit('1000000'), 1000000);
    expect(parseLimit('1000001'), isNull);
  });

  testWidgets('the Models page fits a phone', (tester) async {
    await open(
      tester,
      modelsServer(adult: true),
      'Models',
      size: const Size(360, 780),
    );
    await tapButton(tester, 'Add a model');
  });
}
