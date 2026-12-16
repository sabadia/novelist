import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

Future<void> show(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    ShadApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: SizedBox(width: 600, height: 800, child: child),
    ),
  );
  await tester.pump();
}

Widget view(AsyncValue<List<String>> value, {VoidCallback? onRetry}) =>
    AsyncView<List<String>>(
      value: value,
      onRetry: onRetry,
      data: (context, items) => Text(items.join(',')),
    );

void main() {
  testWidgets('loading is a skeleton, not a spinner or text', (tester) async {
    await show(tester, view(const AsyncLoading()));
    expect(find.byType(SkeletonList), findsOneWidget);
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('data is shown', (tester) async {
    await show(tester, view(const AsyncData(['a', 'b'])));
    expect(find.text('a,b'), findsOneWidget);
  });

  testWidgets('nothing is said plainly, and the caller may say it better', (
    tester,
  ) async {
    await show(tester, view(const AsyncData(<String>[])));
    expect(find.text('Nothing here yet.'), findsOneWidget);
    await show(
      tester,
      AsyncView<List<String>>(
        value: const AsyncData(<String>[]),
        empty: const Text('No novels yet'),
        data: (context, items) => const SizedBox(),
      ),
    );
    expect(find.text('No novels yet'), findsOneWidget);
  });

  testWidgets('an error is in words, with the request id and a retry', (
    tester,
  ) async {
    var retried = 0;
    await show(
      tester,
      view(
        const AsyncError(
          AppError(AppErrorKind.server, requestId: 'req-42'),
          StackTrace.empty,
        ),
        onRetry: () => retried++,
      ),
    );
    expect(find.textContaining('The server had a problem'), findsOneWidget);
    expect(find.text('Request id: req-42'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retried, 1);
  });

  testWidgets('a stale item offers a reload', (tester) async {
    await show(
      tester,
      view(
        const AsyncError(
          AppError(AppErrorKind.stale, status: 412),
          StackTrace.empty,
        ),
        onRetry: () {},
      ),
    );
    expect(find.text('Reload'), findsOneWidget);
  });

  testWidgets('an error that is not ours never shows its own text', (
    tester,
  ) async {
    await show(
      tester,
      view(
        AsyncError(
          Exception('SocketException at 10.0.0.5:8000 /home/me/secret'),
          StackTrace.empty,
        ),
      ),
    );
    expect(find.text('Something went wrong.'), findsOneWidget);
    expect(find.textContaining('10.0.0.5'), findsNothing);
    expect(find.textContaining('secret'), findsNothing);
  });

  testWidgets('a rate limit says how long to wait', (tester) async {
    await show(
      tester,
      view(
        const AsyncError(
          AppError(AppErrorKind.rateLimited, retryAfter: Duration(seconds: 12)),
          StackTrace.empty,
        ),
      ),
    );
    expect(find.textContaining('12 seconds'), findsOneWidget);
  });

  testWidgets('a refresh keeps the data on screen', (tester) async {
    var round = 0;
    final gate = <Completer<List<String>>>[];
    final provider = FutureProvider<List<String>>((ref) {
      final completer = Completer<List<String>>();
      gate.add(completer);
      round++;
      return completer.future;
    });
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: ShadApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Consumer(
            builder: (context, ref, _) => view(ref.watch(provider)),
          ),
        ),
      ),
    );
    gate.first.complete(['a']);
    await tester.pump();
    await tester.pump();
    expect(find.text('a'), findsOneWidget);

    container.invalidate(provider);
    await tester.pump();
    expect(round, 2);
    expect(
      find.text('a'),
      findsOneWidget,
      reason: 'old data stays while loading',
    );
    expect(find.byType(SkeletonList), findsNothing);
  });

  testWidgets('the skeleton holds still when animations are off', (
    tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: ShadApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SkeletonList(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    // Nothing is scheduled to animate, so pumping to idle returns at once.
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 1),
    );
  });
}
