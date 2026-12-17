import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/core/router.dart';

import 'layout_sweep_test.dart' as sweep;
import 'support/app_harness.dart';
import 'support/fonts.dart';
import 'support/novel_fixtures.dart';

/// WCAG 2.2 success criterion 2.5.8: a target is at least 24 by 24 pixels.
/// (Flutter's own Android guideline asks for 48, which the app's compact
/// buttons do not meet; 24 is the AA bar.)
class _MinimumTargetSize extends AccessibilityGuideline {
  const _MinimumTargetSize();

  @override
  String get description => 'Tap targets should be at least 24 by 24 pixels';

  @override
  FutureOr<Evaluation> evaluate(WidgetTester tester) {
    var result = const Evaluation.pass();
    void visit(SemanticsNode node) {
      final tappable = node.getSemanticsData().hasAction(SemanticsAction.tap);
      final hidden = node.getSemanticsData().flagsCollection.isHidden;
      if (tappable && !hidden) {
        final size = node.rect.size;
        // A target scrolled half out of its row is cut by the edge of the row:
        // what is left is not the size of the button.
        final clip = node.parentSemanticsClipRect;
        final box = node.transform == null
            ? node.rect
            : MatrixUtils.transformRect(node.transform!, node.rect);
        final cut =
            clip != null &&
            (box.left <= clip.left + 0.5 ||
                box.right >= clip.right - 0.5 ||
                box.top <= clip.top + 0.5 ||
                box.bottom >= clip.bottom - 0.5);
        if (!cut && (size.width < 23.5 || size.height < 23.5)) {
          result += Evaluation.fail('$size at ${node.rect}: "${node.label}"');
        }
      }
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(
      tester
          .binding
          .renderViews
          .first
          .owner!
          .semanticsOwner!
          .rootSemanticsNode!,
    );
    return result;
  }
}

/// Flutter's own accessibility guidelines over every main screen, light and
/// dark: tap targets big enough, every tap target named, text contrast.
void main() {
  setUpAll(loadAppFonts);
  final routes = [
    '/',
    '/settings',
    for (final s in sweep.sections) '/novels/$novelId/$s',
    for (final a in sweep.admin) '/admin/$a',
  ];
  for (final mode in ['light', 'dark']) {
    for (final route in routes) {
      testWidgets('accessibility: $mode $route', (tester) async {
        final handle = tester.ensureSemantics();
        final c = await pumpApp(
          tester,
          server: sweep.sweepServer(),
          prefs: {
            ...sweep.signedIn,
            'adult.confirmed': true,
            'theme.mode': mode,
          },
          tokens: const {'p1': 'nvl_good'},
          size: const Size(360, 780),
        );
        c.read(routerProvider).go(route);
        // The server's answers are decoded on another isolate, in real time, so
        // let real time pass between frames until nothing is still fading in.
        for (var i = 0; i < 6; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 150)),
          );
          await tester.pump(const Duration(milliseconds: 500));
        }
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(const _MinimumTargetSize()));
        // The contrast guideline measures rendered pixels, which anti-alias lighter on
        // Linux than on a Mac, so on CI contrast is held by the colour maths in
        // design/accent_test.dart instead (every scheme, text on page and card).
        if (Platform.environment['CI'] != 'true') {
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        handle.dispose();
      });
    }
  }
}
