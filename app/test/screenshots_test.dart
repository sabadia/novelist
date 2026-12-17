// Renders the app's main screens to PNG files for the documentation. It renders and writes
// nothing unless NOVELIST_SCREENSHOTS names a folder, and it loads no fonts then either:
//
//   NOVELIST_SCREENSHOTS=../documentation/assets/screens flutter test test/screenshots_test.dart
//
// The data is the synthetic fixture the widget tests use (a novel called "The Lighthouse"),
// drawn with the app's bundled fonts. It is an illustration, not a recording of a real server.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/core/router.dart';

import 'layout_sweep_test.dart' as sweep;
import 'support/app_harness.dart';
import 'support/fake_server.dart';
import 'support/fonts.dart';
import 'support/novel_fixtures.dart';

class Shot {
  const Shot(this.name, this.route, this.size);
  final String name;
  final String route;
  final Size size;
}

const desktop = Size(1280, 800);
const phone = Size(390, 844);

final shots = [
  Shot('library', '/', desktop),
  Shot('overview', '/novels/$novelId/overview', desktop),
  Shot('outline', '/novels/$novelId/outline', desktop),
  Shot('bible', '/novels/$novelId/bible', desktop),
  Shot('jobs', '/novels/$novelId/jobs', desktop),
  Shot('admin-status', '/admin/status', desktop),
  Shot('settings', '/settings', desktop),
  Shot('phone-overview', '/novels/$novelId/overview', phone),
];

/// The icon fonts of the packages, so icons are drawn and not squares.
Future<void> loadPackageFonts() async {
  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final family in manifest.cast<Map<String, dynamic>>()) {
    final name = family['family'] as String;
    if (!name.startsWith('packages/')) continue;
    final loader = FontLoader(name);
    for (final font in (family['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(Uri.decodeFull(font['asset'] as String)));
    }
    await loader.load();
  }
}

void main() {
  final folder = Platform.environment['NOVELIST_SCREENSHOTS'];
  final dir = folder == null || folder.isEmpty ? null : folder;
  setUpAll(() async {
    if (dir == null) return;
    await loadAppFonts();
    await loadPackageFonts();
  });
  for (final mode in ['light', 'dark']) {
    for (final shot in shots) {
      testWidgets('screenshot ${shot.name} $mode', skip: dir == null, (
        tester,
      ) async {
        final info = FakeServer.infoJson(
          features: {'pairing': true, 'worker_status': true},
        )..['models_configured'] = true;
        final server = novelServer()
          ..reply('GET /v1/info', Reply.ok(info))
          ..on(
            'GET /v1/admin/worker',
            (o) => Reply.ok({
              'alive': true,
              'alive_within_seconds': 30,
              'queued_jobs': 0,
              'running_jobs': 1,
              'workers': <Object?>[],
            }),
          );
        final c = await pumpApp(
          tester,
          server: server,
          prefs: {...sweep.signedIn, 'theme.mode': mode},
          tokens: const {'p1': 'nvl_good'},
          size: shot.size,
        );
        c.read(routerProvider).go(shot.route);
        for (var i = 0; i < 6; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 150)),
          );
          await tester.pump(const Duration(milliseconds: 500));
        }
        await tester.pumpAndSettle();
        final boundary = tester.renderObject(
          find.byType(RepaintBoundary).first,
        ) as RenderRepaintBoundary;
        final bytes = await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 1.5);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          return data!.buffer.asUint8List();
        });
        await tester.runAsync(() async {
          final file = File('$dir/${shot.name}-$mode.png');
          await file.create(recursive: true);
          await file.writeAsBytes(bytes!);
        });
      });
    }
  }
}
