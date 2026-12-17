import 'package:dio/dio.dart' show RequestOptions;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderContainer;
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/core/preferences.dart';
import 'package:novelist_app/core/router.dart';
import 'package:novelist_app/features/adult/content_draft.dart';
import 'package:novelist_app/features/jobs/job_text.dart';
import 'package:novelist_app/l10n/l10n.dart';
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
const adult = {...signedIn, 'adult.confirmed': true};

/// A server that may or may not allow explicit fiction, and whose token may or
/// may not have been allowed it.
FakeServer adultServer({
  bool feature = true,
  bool consent = true,
  bool explicit = true,
  String role = 'owner',
  int? heat,
}) {
  final novel = novelJson(
    title: explicit ? 'Monsoon' : 'The Lighthouse',
    content: explicit ? explicitContentJson() : null,
  );
  return novelServer(
      role: role,
      novel: novel,
      outline: outlineJson(heat: heat),
    )
    ..reply(
      'GET /v1/info',
      Reply.ok(
        FakeServer.infoJson(
          features: {
            'pairing': true,
            'worker_status': true,
            'adult_content': feature,
          },
        ),
      ),
    )
    ..on(
      'GET /v1/me',
      (o) => Reply.ok(FakeServer.meJson(role: role, adultContent: consent)),
    )
    ..on('POST /v1/novels', (o) => Reply(201, novel))
    ..on('PATCH /v1/novels/$novelId', (o) => Reply.ok(novel))
    ..on(
      'PATCH /v1/novels/$novelId/scenes/${sceneId(0)}',
      (o) => Reply.ok(sceneJson(0, heat: heat)),
    );
}

String sceneId(int i) => '22222222-2222-4222-8222-22222222222$i';

Future<ProviderContainer> start(
  WidgetTester tester,
  FakeServer server, {
  Map<String, Object> prefs = adult,
  Size size = const Size(1400, 3000),
}) => pumpApp(
  tester,
  server: server,
  prefs: prefs,
  tokens: const {'p1': 'nvl_good'},
  size: size,
);

Future<void> tapText(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label).last);
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Finder inDialog(Finder matching) =>
    find.descendant(of: find.byType(ShadDialog), matching: matching);

RequestOptions post(FakeServer s) =>
    s.requests.singleWhere((r) => r.method == 'POST' && r.path == '/v1/novels');

Map<String, Object?> sentContent(FakeServer s) =>
    ((post(s).data as Map)['content'] as Map).cast<String, Object?>();

void main() {
  setUpAll(loadAppFonts);

  group('the content draft', () {
    test('a plain novel is plain, and any change is not', () {
      expect(const ContentDraft().isPlain, isTrue);
      expect(const ContentDraft(rating: 'mature').isPlain, isFalse);
      expect(const ContentDraft(lanes: {'swap'}).isPlain, isFalse);
      expect(const ContentDraft(minAge: '21').isPlain, isFalse);
    });

    test('an age under 18 or a half-given length cannot be sent', () {
      expect(const ContentDraft().faults(), isEmpty);
      for (final bad in ['17', '100', 'x', '', '18.5']) {
        expect(ContentDraft(minAge: bad).faults(), {
          ContentFault.minAge,
        }, reason: bad);
      }
      expect(const ContentDraft(minAge: '99').faults(), isEmpty);
      expect(const ContentDraft(wordsLow: '2000').faults(), {
        ContentFault.words,
      });
      expect(const ContentDraft(wordsLow: '0', wordsHigh: '5').faults(), {
        ContentFault.words,
      });
      expect(
        const ContentDraft(wordsLow: '2800', wordsHigh: '100001').faults(),
        {ContentFault.words},
      );
      expect(
        const ContentDraft(wordsLow: '100001', wordsHigh: '100002').faults(),
        {ContentFault.words},
      );
      expect(const ContentDraft(wordsLow: '100001', wordsHigh: '5').faults(), {
        ContentFault.words,
      });
      expect(
        const ContentDraft(wordsLow: '1', wordsHigh: '100000').faults(),
        isEmpty,
      );
      expect(
        const ContentDraft(wordsLow: '2800', wordsHigh: '3200').faults(),
        isEmpty,
      );
    });

    test('a profile keeps what was chosen, and a dialect of the other language is dropped', () {
      const draft = ContentDraft(
        genre: 'erotica',
        rating: 'explicit',
        form: 'one_shot',
        lanes: {'step_family', 'power_play'},
        dialect: 'bn_bd',
        dialogueFormat: 'script',
        minAge: '21',
        wordsLow: '2800',
        wordsHigh: '3200',
      );
      final bn = draft.toProfile(language: 'bn');
      expect(bn.rating!.name, 'explicit');
      expect(bn.form!.name, 'oneShot');
      expect(bn.lanes!.map((l) => l.name).toSet(), {'stepFamily', 'powerPlay'});
      expect(bn.dialect!.name, 'bnBd');
      expect(bn.dialogueFormat!.name, 'script');
      expect(bn.minAge, 21);
      expect(bn.chapterWords!.low, 2800);
      expect(draft.toProfile(language: 'en').dialect, isNull);
      expect(ContentDraft.from(bn).sameAs(draft), isTrue);
    });

    test('dialects are the language\'s own', () {
      expect(dialectsFor('en'), ['en']);
      expect(dialectsFor('bn'), ['bn_bd', 'bn_kolkata']);
    });
  });

  group('creating', () {
    testWidgets(
      'the content is offered only when the server and the token allow it',
      (tester) async {
        for (final (feature, consent) in [
          (true, true),
          (false, true),
          (true, false),
        ]) {
          await start(tester, adultServer(feature: feature, consent: consent));
          await tapText(tester, 'New novel');
          expect(
            find.text('Themes you allow'),
            feature && consent ? findsOneWidget : findsNothing,
            reason: 'feature $feature, consent $consent',
          );
          await tester.pumpWidget(const SizedBox());
        }
      },
    );

    testWidgets('an explicit novel is sent with its profile', (tester) async {
      final server = adultServer(explicit: false);
      await start(tester, server);
      await tapText(tester, 'New novel');
      await tester.enterText(
        inDialog(find.byType(EditableText)).first,
        'Monsoon',
      );
      await tapText(tester, 'Explicit');
      await tapText(tester, 'Erotica');
      await tapText(tester, 'Serial');
      await tapText(tester, 'Household');
      await tapText(tester, 'Script (name- line)');
      await tester.enterText(find.byKey(const ValueKey('min-age')), '21');
      await tester.enterText(find.byKey(const ValueKey('words-low')), '2800');
      await tester.enterText(find.byKey(const ValueKey('words-high')), '3200');
      await tapText(tester, 'Create novel');
      final content = sentContent(server);
      expect(content['rating'], 'explicit');
      expect(content['genre'], 'erotica');
      expect(content['form'], 'serial');
      expect(content['lanes'], ['household']);
      expect(content['dialogue_format'], 'script');
      expect(content['min_age'], 21);
      expect(content['chapter_words'], {'low': 2800, 'high': 3200});
    });

    testWidgets('an age under 18 is not sent', (tester) async {
      final server = adultServer(explicit: false);
      await start(tester, server);
      await tapText(tester, 'New novel');
      await tester.enterText(
        inDialog(find.byType(EditableText)).first,
        'Monsoon',
      );
      await tester.enterText(find.byKey(const ValueKey('min-age')), '17');
      await tapText(tester, 'Create novel');
      expect(find.text('A whole number from 18 to 99.'), findsOneWidget);
      expect(server.requests.where((r) => r.method == 'POST'), isEmpty);
    });

    testWidgets(
      'choosing explicit asks for an 18+ confirmation once on this device',
      (tester) async {
        final server = adultServer(explicit: false);
        final container = await start(tester, server, prefs: signedIn);
        await tapText(tester, 'New novel');
        await tapText(tester, 'Explicit');
        expect(find.text('This part of the app is for adults'), findsOneWidget);
        await tapText(tester, 'Cancel');
        // Declined: the rating did not change.
        await tapText(tester, 'Create novel');
        expect(
          find.text('Give it a name.'),
          findsNothing,
        ); // form untouched by the dialog
        await tapText(tester, 'Explicit');
        await tapText(tester, 'I am 18 or older');
        expect(
          container.read(sharedPreferencesProvider).getBool('adult.confirmed'),
          isTrue,
        );
        await tapText(tester, 'General');
        await tapText(tester, 'Explicit');
        expect(find.text('This part of the app is for adults'), findsNothing);
      },
    );

    testWidgets('a server refusal is said in words', (tester) async {
      for (final (code, text) in [
        (
          'content.adult_disabled',
          'This server has explicit fiction turned off.',
        ),
        (
          'content.consent_required',
          'Your token is not allowed explicit novels.',
        ),
      ]) {
        final server = adultServer(explicit: false)
          ..on('POST /v1/novels', (o) => Reply.problem(403, code));
        await start(tester, server);
        await tapText(tester, 'New novel');
        await tester.enterText(inDialog(find.byType(EditableText)).first, 'X');
        await tapText(tester, 'Create novel');
        expect(find.textContaining(text), findsOneWidget, reason: code);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('the dialog fits a phone', (tester) async {
      await start(
        tester,
        adultServer(explicit: false),
        size: const Size(360, 780),
      );
      await tapText(tester, 'New novel');
      await tapText(tester, 'Explicit');
      await tapText(tester, 'Step-family');
    });
  });

  group('the library', () {
    testWidgets('an explicit novel carries the 18+ mark', (tester) async {
      await start(tester, adultServer());
      expect(find.text('Monsoon'), findsOneWidget);
      expect(find.text('18+'), findsOneWidget);
    });

    testWidgets('an ordinary novel does not', (tester) async {
      await start(tester, adultServer(explicit: false));
      expect(find.text('18+'), findsNothing);
    });

    testWidgets(
      'the hide setting leaves explicit novels out and says how many',
      (tester) async {
        await start(
          tester,
          adultServer(),
          prefs: {...adult, 'adult.hide': true},
        );
        expect(find.text('Monsoon'), findsNothing);
        expect(
          find.text('1 explicit novel is hidden on this device.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'the setting is offered where explicit fiction is, and turns hiding on',
      (tester) async {
        final container = await start(tester, adultServer());
        container.read(routerProvider).go('/settings');
        await tester.pumpAndSettle();
        expect(
          find.text('Hide explicit novels in the library'),
          findsOneWidget,
        );
        await tester.tap(find.text('Hide explicit novels in the library'));
        await tester.pumpAndSettle();
        expect(
          container.read(sharedPreferencesProvider).getBool('adult.hide'),
          isTrue,
        );
      },
    );

    testWidgets('the setting is not there without the feature', (tester) async {
      final container = await start(tester, adultServer(feature: false));
      container.read(routerProvider).go('/settings');
      await tester.pumpAndSettle();
      expect(find.text('Hide explicit novels in the library'), findsNothing);
    });
  });

  group('opening', () {
    testWidgets('an explicit novel waits for the 18+ confirmation, once', (
      tester,
    ) async {
      final container = await start(tester, adultServer(), prefs: signedIn);
      await tapText(tester, 'Monsoon');
      expect(
        find.text(
          'This novel is rated explicit. Confirm that you are 18 or older to open it.',
        ),
        findsOneWidget,
      );
      expect(find.text('Overview'), findsNothing);
      await tapText(tester, 'I am 18 or older');
      expect(find.text('Overview'), findsWidgets);
      expect(
        container.read(sharedPreferencesProvider).getBool('adult.confirmed'),
        isTrue,
      );
    });

    testWidgets('declining goes back to the library', (tester) async {
      final container = await start(tester, adultServer(), prefs: signedIn);
      await tapText(tester, 'Monsoon');
      await tapText(tester, 'All novels');
      expect(
        container.read(routerProvider).routeInformationProvider.value.uri.path,
        '/',
      );
    });

    testWidgets('an ordinary novel needs no confirmation', (tester) async {
      await start(tester, adultServer(explicit: false), prefs: signedIn);
      await tapText(tester, 'The Lighthouse');
      expect(find.textContaining('Confirm that you are 18'), findsNothing);
      expect(find.text('Overview'), findsWidgets);
    });

    testWidgets('a confirmed device goes straight in', (tester) async {
      await start(tester, adultServer());
      await tapText(tester, 'Monsoon');
      expect(find.textContaining('Confirm that you are 18'), findsNothing);
    });
  });

  group('the brief', () {
    Future<void> openBrief(WidgetTester tester, FakeServer server) async {
      await start(tester, server);
      await tapText(tester, 'Monsoon');
      await tapText(tester, 'Brief');
    }

    testWidgets(
      'shows what the novel has, and an unchanged profile is not sent',
      (tester) async {
        final server = adultServer();
        await openBrief(tester, server);
        expect(find.text('Themes you allow'), findsOneWidget);
        expect(find.byKey(const ValueKey('min-age')), findsOneWidget);
        await tester.enterText(find.byType(EditableText).first, 'Monsoon 2');
        await tapText(tester, 'Save changes');
        final patch = server.requests.singleWhere(
          (r) => r.method == 'PATCH' && r.path == '/v1/novels/$novelId',
        );
        expect((patch.data as Map).containsKey('content'), isFalse);
      },
    );

    testWidgets(
      'a changed theme is sent, and a locked genre is said in words',
      (tester) async {
        final server = adultServer()
          ..on(
            'PATCH /v1/novels/$novelId',
            (o) => Reply.problem(409, 'novel.content_locked'),
          );
        await openBrief(tester, server);
        await tapText(tester, 'Swap');
        await tapText(tester, 'Save changes');
        final patch = server.requests.singleWhere((r) => r.method == 'PATCH');
        expect(
          ((patch.data as Map)['content'] as Map)['lanes'],
          contains('swap'),
        );
        expect(
          find.textContaining('cannot change once the story bible'),
          findsOneWidget,
        );
      },
    );

    testWidgets('a token without consent sees no content settings', (
      tester,
    ) async {
      await start(tester, adultServer(consent: false, explicit: false));
      await tapText(tester, 'The Lighthouse');
      await tapText(tester, 'Brief');
      expect(find.text('Themes you allow'), findsNothing);
    });
  });

  group('heat in the outline', () {
    Future<void> openOutline(WidgetTester tester, FakeServer server) async {
      await start(tester, server);
      await tapText(tester, 'Monsoon');
      await tapText(tester, 'Outline');
      await tester.tap(find.text('One'));
      await tester.pumpAndSettle();
      // The chapter opens with a short animation.
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('a scene\'s heat is shown, and set from the dialog', (
      tester,
    ) async {
      final server = adultServer(heat: 2);
      await openOutline(tester, server);
      expect(find.text('Heat 2'), findsWidgets);
      await tester.tap(find.text('Edit scene').first);
      await tester.pumpAndSettle();
      expect(
        find.text(
          '0 is none on the page; 3 is explicit; 4 is the peak of the story.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(ShadButton, '3'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Save changes');
      final patch = server.requests.singleWhere((r) => r.method == 'PATCH');
      expect((patch.data as Map)['heat'], 3);
    });

    testWidgets('"None planned" clears it with an explicit null', (
      tester,
    ) async {
      final server = adultServer(heat: 2);
      await openOutline(tester, server);
      await tester.tap(find.text('Edit scene').first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ShadButton, 'None planned'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Save changes');
      final patch = server.requests.singleWhere((r) => r.method == 'PATCH');
      final body = patch.data as Map;
      expect(body.containsKey('heat'), isTrue);
      expect(body['heat'], isNull);
      expect(patch.headers['If-Match'], '"1"');
    });

    testWidgets('an ordinary novel has no heat', (tester) async {
      final server = adultServer(explicit: false);
      await start(tester, server);
      await tapText(tester, 'The Lighthouse');
      await tapText(tester, 'Outline');
      await tester.tap(find.text('One'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit scene').first);
      await tester.pumpAndSettle();
      expect(find.text('Heat'), findsNothing);
    });

    testWidgets('someone not allowed explicit novels sees no heat', (
      tester,
    ) async {
      await start(tester, adultServer(heat: 2, consent: false));
      // The novel would be hidden from such a token by the server; if it were
      // not, the app still offers nothing.
      expect(find.text('Heat 2'), findsNothing);
    });
  });

  group('words for what the server says', () {
    testWidgets('job failures from the floor and the route', (tester) async {
      await start(tester, adultServer());
      final l10n = AppLocalizations.of(
        tester.element(find.byType(Directionality).first),
      );
      for (final code in [
        'floor.minor',
        'floor.age_vague',
        'floor.age_missing',
      ]) {
        expect(jobErrorText(l10n, code), contains('adult age'), reason: code);
      }
      for (final code in [
        'floor.violation',
        'floor.bestiality',
        'floor.real_person',
      ]) {
        expect(
          jobErrorText(l10n, code),
          contains('no setting turns off'),
          reason: code,
        );
      }
      expect(
        jobErrorText(l10n, 'floor.classifier_unavailable'),
        allOf(contains('classifier'), isNot(contains('floor.'))),
      );
      expect(
        jobErrorText(l10n, 'model.no_uncensored_route'),
        contains('marked as allowed'),
      );
      expect(
        jobErrorText(l10n, 'floor.unheard_of'),
        contains('floor.unheard_of'),
      );
    });
  });
}
