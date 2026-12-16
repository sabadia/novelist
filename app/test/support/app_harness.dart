import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/app.dart';
import 'package:novelist_app/core/preferences.dart';
import 'package:novelist_app/design/theme_settings.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/auth/token_store.dart';
import 'package:novelist_app/features/exports/exports_repository.dart';
import 'package:novelist_app/features/jobs/jobs_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_events.dart';

class FakeSystemAccent extends SystemAccentNotifier {
  FakeSystemAccent(this.accent);
  final Color? accent;

  @override
  Color? build() => accent;
}

/// The whole app on a fake network, with nothing saved unless asked.
Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  Map<String, String> tokens = const {},
  HttpClientAdapter? server,
  FakeEvents? events,
  FileSaver? saver,
  Color? systemAccent,
  String appVersion = '1.0.2',
  Size size = const Size(900, 1400),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues(prefs);
  final store = MemoryTokenStore();
  for (final entry in tokens.entries) {
    await store.write(entry.key, entry.value);
  }
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(
        await SharedPreferences.getInstance(),
      ),
      appVersionProvider.overrideWithValue(appVersion),
      persistentTokenStoreProvider.overrideWithValue(store),
      httpAdapterProvider.overrideWithValue(server),
      // Never the real network: a quiet stream unless the test says otherwise.
      streamingClientProvider.overrideWithValue(
        (events ?? FakeEvents()).client,
      ),
      // Never a real dialog: saving does nothing unless the test says so.
      fileSaverProvider.overrideWithValue(saver ?? (_, _, _) async => true),
      systemAccentProvider.overrideWith(() => FakeSystemAccent(systemAccent)),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const NovelistApp()),
  );
  await tester.pumpAndSettle();
  return container;
}
