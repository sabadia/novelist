import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/core/format.dart';
import 'package:novelist_app/features/exports/exports_repository.dart';
import 'package:novelist_client/novelist_client.dart' show ExportFormat;
import 'package:shadcn_ui/shadcn_ui.dart' show ShadButton;

import '../support/app_harness.dart';
import '../support/fake_server.dart';
import '../support/novel_fixtures.dart';

const signedIn = {
  'servers.profiles':
      '[{"id":"p1","name":"Home","url":"http://localhost:8000"}]',
  'servers.active': 'p1',
};

const listPath = '/v1/novels/$novelId/exports';
const startRoute = 'POST /v1/novels/$novelId/jobs/export';
const exportId = 'cccccccc-cccc-4ccc-8ccc-ccccccccccc1';

Map<String, Object?> exportJson({
  String id = exportId,
  String format = 'epub',
  String filename = 'the-lighthouse.epub',
  bool expired = false,
}) => {
  'id': id,
  'novel_id': novelId,
  'branch_id': 'b1',
  'format': format,
  'filename': filename,
  'words': 12500,
  'size_bytes': 48128,
  'created_at': '2026-12-16T10:00:00Z',
  'expires_at': '2026-12-17T10:00:00Z',
  'expired': expired,
};

FakeServer exportServer({
  String role = 'owner',
  List<Map<String, Object?>>? exports,
}) {
  return novelServer(
      role: role,
      grants: role == 'owner' ? const {} : {novelId: role},
    )
    ..reply('GET $listPath', Reply.ok(page(exports ?? [exportJson()])))
    ..on('GET /v1/exports/$exportId/download', (o) => Reply.ok('not used'))
    ..on(startRoute, (o) => Reply(202, jobJson('queued', kind: 'export')))
    ..reply('GET /v1/jobs/$jobId', Reply.ok(jobJson('queued', kind: 'export')));
}

class Saved {
  final files = <(String, String)>[];
  bool cancel = false;
  Object? fail;

  Future<bool> call(String name, Uint8List bytes, String mimeType) async {
    if (fail case final error?) throw error;
    files.add((name, mimeType));
    return !cancel;
  }
}

Future<void> openExports(
  WidgetTester tester,
  FakeServer server, {
  Saved? saved,
}) async {
  await pumpApp(
    tester,
    server: server,
    prefs: signedIn,
    tokens: const {'p1': 'nvl_good'},
    size: const Size(1600, 2000),
    saver: saved?.call,
  );
  await tester.tap(find.text('The Lighthouse').first);
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Exports'));
  await tester.tap(find.text('Exports'));
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label).last);
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('lists exports with size and expiry', (tester) async {
    await openExports(tester, exportServer());
    expect(find.text('the-lighthouse.epub'), findsOneWidget);
    expect(find.textContaining('12,500 words · 47.0 KB'), findsOneWidget);
    expect(find.textContaining('Expires '), findsOneWidget);
  });

  testWidgets('an export is made in the chosen format', (tester) async {
    final server = exportServer(exports: []);
    await openExports(tester, server);
    expect(find.text('No exports yet.'), findsOneWidget);
    await tapText(tester, 'DOCX');
    await tapText(tester, 'Make an export');
    final post = server.requests.singleWhere((r) => r.method == 'POST');
    expect((post.data as Map)['format'], 'docx');
    expect('${post.headers['Idempotency-Key']}', matches(r'^[0-9a-f]{32}$'));
    expect(find.text('Export job'), findsOneWidget);
  });

  testWidgets('a download goes to the save dialog with its name', (
    tester,
  ) async {
    final saved = Saved();
    final server = exportServer();
    await openExports(tester, server, saved: saved);
    await tapText(tester, 'Download');
    expect(saved.files, [('the-lighthouse.epub', 'application/epub+zip')]);
    expect(find.text('Saved the-lighthouse.epub.'), findsOneWidget);
    final get = server.requests.last;
    expect(get.path, '/v1/exports/$exportId/download');
    expect(get.headers['Authorization'], 'Bearer nvl_good');
  });

  testWidgets('cancelling the dialog claims nothing', (tester) async {
    final saved = Saved()..cancel = true;
    await openExports(tester, exportServer(), saved: saved);
    await tapText(tester, 'Download');
    expect(find.textContaining('Saved'), findsNothing);
  });

  testWidgets('a file that cannot be written is said', (tester) async {
    final saved = Saved()..fail = const FileSystemException('full');
    await openExports(tester, exportServer(), saved: saved);
    await tapText(tester, 'Download');
    expect(find.text('The file could not be saved.'), findsOneWidget);
  });

  testWidgets('an export that expired meanwhile is said and reread', (
    tester,
  ) async {
    final saved = Saved();
    final server = exportServer()
      ..on(
        'GET /v1/exports/$exportId/download',
        (o) => Reply.problem(410, 'export.expired'),
      );
    await openExports(tester, server, saved: saved);
    int lists() => server.requests.where((r) => r.path == listPath).length;
    final before = lists();
    await tapText(tester, 'Download');
    expect(saved.files, isEmpty);
    expect(find.textContaining('expired'), findsWidgets);
    expect(lists(), greaterThan(before));
  });

  testWidgets('an expired one cannot be downloaded', (tester) async {
    await openExports(
      tester,
      exportServer(exports: [exportJson(expired: true)]),
    );
    expect(find.text('Expired'), findsOneWidget);
    final button = tester.widget<ShadButton>(
      find.widgetWithText(ShadButton, 'Download'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('a viewer downloads but does not make exports', (tester) async {
    final saved = Saved();
    await openExports(tester, exportServer(role: 'viewer'), saved: saved);
    expect(find.text('Make an export'), findsNothing);
    await tapText(tester, 'Download');
    expect(saved.files, hasLength(1));
  });

  test('each format has its media type', () {
    for (final format in ExportFormat.values) {
      expect(mimeTypeOf(format), contains('/'), reason: '$format');
    }
    expect({for (final f in ExportFormat.values) mimeTypeOf(f)}, hasLength(3));
  });

  test('sizes read as people write them', () {
    expect(formatBytes(812), '812 B');
    expect(formatBytes(14540), '14.2 KB');
    expect(formatBytes(3670016), '3.5 MB');
  });

  test('the macOS app may write the file the person chose', () {
    for (final file in ['Release', 'DebugProfile']) {
      expect(
        File('macos/Runner/$file.entitlements').readAsStringSync(),
        contains('com.apple.security.files.user-selected.read-write'),
      );
    }
  });
}
