import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/core/router.dart';
import 'package:novelist_app/design/pressable.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'layout_sweep_test.dart' as sweep;
import 'support/app_harness.dart';
import 'support/fonts.dart';
import 'support/novel_fixtures.dart';

/// Every control that answers a tap, in screen coordinates.
List<(Rect, String)> tappable(WidgetTester tester) {
  final found = <(Rect, String)>[];
  void visit(SemanticsNode node, Matrix4 parent) {
    final to = node.transform == null
        ? parent
        : parent.multiplied(node.transform!);
    final data = node.getSemanticsData();
    if (data.hasAction(SemanticsAction.tap) && !data.flagsCollection.isHidden) {
      found.add((MatrixUtils.transformRect(to, node.rect), node.label));
    }
    node.visitChildren((child) {
      visit(child, to);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
    Matrix4.identity(),
  );
  return found;
}

/// The places Tab stops at, from the first to the one before it comes round.
Future<List<FocusNode>> tabStops(WidgetTester tester) async {
  final stops = <FocusNode>[];
  for (var i = 0; i < 150; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final focus = FocusManager.instance.primaryFocus;
    if (focus == null) continue;
    if (stops.contains(focus)) break;
    stops.add(focus);
  }
  return stops;
}

/// A control the keyboard can reach has a focus stop at its centre, or is
/// part of a control-sized stop (a select's text is inside the select).
bool reachable(Rect control, List<FocusNode> stops) => stops.any((stop) {
  final box = stop.rect;
  if (control.inflate(3).contains(box.center)) return true;
  final controlSized = box.width <= 400 && box.height <= 80;
  return controlSized && box.inflate(3).contains(control.center);
});

void main() {
  setUpAll(loadAppFonts);

  final routes = [
    '/',
    '/settings',
    for (final s in sweep.sections) '/novels/$novelId/$s',
    for (final a in sweep.admin) '/admin/$a',
  ];
  for (final route in routes) {
    testWidgets('the keyboard reaches every control on $route', (tester) async {
      final handle = tester.ensureSemantics();
      final c = await pumpApp(
        tester,
        server: sweep.sweepServer(),
        prefs: {...sweep.signedIn, 'adult.confirmed': true},
        tokens: const {'p1': 'nvl_good'},
        size: const Size(360, 780),
      );
      c.read(routerProvider).go(route);
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 150)),
        );
        await tester.pump(const Duration(milliseconds: 500));
      }
      await tester.pumpAndSettle();
      final stops = await tabStops(tester);
      expect(stops, isNotEmpty, reason: 'Tab goes nowhere on $route');
      final missed = [
        for (final (box, label) in tappable(tester))
          if (!reachable(box, stops)) '"$label" at $box',
      ];
      expect(missed, isEmpty, reason: 'Tab never reaches these on $route');
      handle.dispose();
    });
  }

  group('Pressable', () {
    testWidgets('takes focus with Tab and acts on Enter and Space', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        ShadApp(
          home: Center(
            child: Pressable(
              onTap: () => taps++,
              child: const SizedBox(width: 80, height: 40),
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, isNotNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(taps, 1, reason: 'Enter presses it');
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(taps, 2, reason: 'Space presses it');
    });

    testWidgets('is a button to a screen reader, with its name', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        ShadApp(
          home: Center(
            child: Pressable(
              label: 'Open it',
              selected: true,
              onTap: () {},
              child: const SizedBox(width: 80, height: 40),
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(Pressable)),
        matchesSemantics(
          label: 'Open it',
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });
  });
}
