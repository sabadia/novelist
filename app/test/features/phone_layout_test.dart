// The section tests run in a wide window. This opens the novel pages at a
// phone's width, in both languages and with the app's own fonts: a layout
// overflow fails the test.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/l10n/generated/app_localizations.dart';

import '../support/app_harness.dart';
import '../support/fake_server.dart';
import '../support/fonts.dart';
import '../support/novel_fixtures.dart';
import 'bible_test.dart' show bibleServer;
import 'branches_test.dart' show branchServer;
import 'canon_test.dart' show canonServer;
import 'editor_test.dart' show editorServer;
import 'exports_test.dart' show exportServer;
import 'job_history_test.dart' show historyServer;
import 'review_test.dart' show reviewServer;
import 'spend_test.dart' show spendServer;

/// A server for each section of a novel.
final sections = <String, FakeServer Function()>{
  'overview': novelServer,
  'outline': novelServer,
  'bible': bibleServer,
  'canon': canonServer,
  'read': editorServer,
  'write': editorServer,
  'jobs': historyServer,
  'brief': novelServer,
  'spend': spendServer,
  'review': reviewServer,
  'branches': branchServer,
  'exports': exportServer,
};

String tabName(AppLocalizations l10n, String section) => switch (section) {
  'overview' => l10n.tabOverview,
  'outline' => l10n.tabOutline,
  'bible' => l10n.tabBible,
  'canon' => l10n.tabCanon,
  'read' => l10n.tabRead,
  'write' => l10n.tabWrite,
  'jobs' => l10n.tabJobs,
  'brief' => l10n.tabBrief,
  'spend' => l10n.tabSpend,
  'review' => l10n.tabReview,
  'branches' => l10n.tabBranches,
  'exports' => l10n.tabExports,
  _ => throw ArgumentError(section),
};

void main() {
  setUpAll(loadAppFonts);

  for (final (language, code) in [('english', 'en'), ('bangla', 'bn')]) {
    for (final MapEntry(key: section, value: server) in sections.entries) {
      testWidgets('$section fits a phone ($language)', (tester) async {
        await pumpApp(
          tester,
          server: server(),
          prefs: {
            'servers.profiles':
                '[{"id":"p1","name":"Home","url":"http://localhost:8000"}]',
            'servers.active': 'p1',
            'ui.locale': language,
          },
          tokens: const {'p1': 'nvl_good'},
          size: const Size(360, 780),
        );
        await tester.tap(find.text('The Lighthouse').first);
        await tester.pumpAndSettle();
        final name = tabName(lookupAppLocalizations(Locale(code)), section);
        await tester.ensureVisible(find.text(name).first);
        await tester.tap(find.text(name).first);
        await tester.pumpAndSettle();
      });
    }
  }

  testWidgets('column widths are offered only where they can matter', (
    tester,
  ) async {
    for (final (size, offered) in [
      (const Size(360, 780), findsNothing),
      (const Size(1200, 800), findsOneWidget),
    ]) {
      await pumpApp(
        tester,
        server: editorServer(),
        prefs: const {
          'servers.profiles':
              '[{"id":"p1","name":"Home","url":"http://localhost:8000"}]',
          'servers.active': 'p1',
        },
        tokens: const {'p1': 'nvl_good'},
        size: size,
      );
      await tester.tap(find.text('The Lighthouse').first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Read'));
      await tester.tap(find.text('Read'));
      await tester.pumpAndSettle();
      expect(find.text('Narrow'), offered, reason: '$size');
      // A new app for the next size, from the start.
      await tester.pumpWidget(const SizedBox());
    }
  });
}
