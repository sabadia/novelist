import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/core/branch.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_client/novelist_client.dart';

/// Asks the person where to keep a file and writes it there. Returns false
/// when they cancel. Tests replace it.
typedef FileSaver = Future<bool> Function(
  String name,
  Uint8List bytes,
  String mimeType,
);

Future<bool> _saveWithPicker(
  String name,
  Uint8List bytes,
  String mimeType,
) async =>
    await FilePicker.saveFile(
      fileName: name,
      bytes: bytes,
      mimeType: mimeType,
    ) !=
    null;

final fileSaverProvider = Provider<FileSaver>((ref) => _saveWithPicker);

String mimeTypeOf(ExportFormat format) {
  if (format == ExportFormat.epub) return 'application/epub+zip';
  if (format == ExportFormat.docx) {
    return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
  }
  return 'text/markdown';
}

/// The exports of a novel. Calls throw an `AppError`.
class ExportsRepository {
  ExportsRepository(this._api, this._branches);

  final ApiConnection _api;
  final Map<String, String> _branches;

  Future<List<ExportView>> list(String novelId) async {
    final found = <ExportView>[];
    String? cursor;
    do {
      final response = await guard(
        () => _api.client.getExportsApi().exportsListExports(
          novelId: novelId,
          cursor: cursor,
          limit: 100,
        ),
      );
      final page = response.data!;
      found.addAll(page.items);
      cursor = page.nextCursor;
    } while (cursor != null);
    return found;
  }

  /// Starts the job that renders the manuscript on the selected branch.
  Future<JobView> start(
    String novelId, {
    required ExportFormat format,
    required String idempotencyKey,
  }) async {
    final response = await guard(
      () => _api.client.getJobsApi().jobsStartExport(
        novelId: novelId,
        branch: _branches[novelId],
        idempotencyKey: idempotencyKey,
        exportRequest: ExportRequest((b) => b.format = format),
      ),
    );
    return response.data!;
  }

  Future<Uint8List> download(String exportId) async {
    final response = await guard(
      () =>
          _api.client.getExportsApi().exportsDownloadExport(exportId: exportId),
    );
    final bytes = response.data;
    if (bytes == null) throw const AppError(AppErrorKind.unknown);
    return bytes;
  }
}

final exportsRepositoryProvider = Provider<ExportsRepository?>((ref) {
  final api = ref.watch(apiProvider);
  return api == null
      ? null
      : ExportsRepository(api, ref.watch(selectedBranchesProvider));
});

final exportsProvider = FutureProvider.autoDispose
    .family<List<ExportView>, String>((ref, novelId) async {
      final repo = ref.watch(exportsRepositoryProvider);
      if (repo == null) throw StateError('not signed in');
      final found = await repo.list(novelId);
      // Newest first.
      return found..sort((a, b) => b.id.compareTo(a.id));
    });
