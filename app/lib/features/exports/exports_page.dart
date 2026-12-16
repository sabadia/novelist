import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/core/format.dart';
import 'package:novelist_app/core/ids.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/exports/exports_repository.dart';
import 'package:novelist_app/features/jobs/job_history.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Making and downloading copies of the manuscript.
class ExportsPage extends ConsumerStatefulWidget {
  const ExportsPage({super.key, required this.novelId});

  final String novelId;

  @override
  ConsumerState<ExportsPage> createState() => _ExportsPageState();
}

String _formatName(ExportFormat format) {
  if (format == ExportFormat.epub) return 'EPUB';
  if (format == ExportFormat.docx) return 'DOCX';
  return 'Markdown';
}

class _ExportsPageState extends ConsumerState<ExportsPage> {
  ExportFormat _format = ExportFormat.epub;
  bool _busy = false;
  String? _downloading;
  String? _saved;
  String? _problem;

  /// One key per format, so pressing again cannot start the same export twice.
  final Map<ExportFormat, String> _keys = {};

  Future<void> _make() async {
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      final job = await ref
          .read(exportsRepositoryProvider)!
          .start(
            widget.novelId,
            format: _format,
            idempotencyKey: _keys[_format] ??= newIdempotencyKey(),
          );
      _keys.remove(_format);
      ref.invalidate(jobHistoryProvider(widget.novelId));
      if (mounted) {
        context.go('/novels/${widget.novelId}/jobs?job=${job.id}');
      }
    } on AppError catch (error) {
      if (mounted) setState(() => _problem = errorText(l10n, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _download(ExportView export) async {
    final l10n = context.l10n;
    setState(() {
      _downloading = export.id;
      _problem = null;
      _saved = null;
    });
    try {
      final bytes = await ref
          .read(exportsRepositoryProvider)!
          .download(export.id);
      final kept = await ref.read(fileSaverProvider)(
        export.filename,
        bytes,
        mimeTypeOf(export.format),
      );
      if (mounted && kept) {
        setState(() => _saved = l10n.exportSaved(export.filename));
      }
    } on AppError catch (error) {
      // It may have expired since the list was read.
      ref.invalidate(exportsProvider(widget.novelId));
      if (mounted) setState(() => _problem = errorText(l10n, error));
    } on Object {
      if (mounted) setState(() => _problem = l10n.exportSaveFailed);
    } finally {
      if (mounted) setState(() => _downloading = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final session = ref.watch(sessionProvider).value;
    final canMake =
        session is SignedIn &&
        session.identity.can(Role.editor, novelId: widget.novelId);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.exportsHint, style: theme.textTheme.muted),
          if (canMake) ...[
            const SizedBox(height: 16),
            Text(l10n.exportFormat, style: theme.textTheme.small),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final format in ExportFormat.values)
                  (format == _format ? ShadButton.secondary : ShadButton.ghost)(
                    size: ShadButtonSize.sm,
                    onPressed: () => setState(() => _format = format),
                    child: Text(_formatName(format)),
                  ),
                ShadButton(
                  size: ShadButtonSize.sm,
                  onPressed: _busy ? null : _make,
                  child: Text(l10n.exportMake),
                ),
              ],
            ),
          ],
          if (_problem != null) ...[
            const SizedBox(height: 12),
            ShadAlert.destructive(description: Text(_problem!)),
          ],
          if (_saved != null) ...[
            const SizedBox(height: 12),
            ShadAlert(description: Text(_saved!)),
          ],
          const SizedBox(height: 20),
          AsyncView<List<ExportView>>(
            value: ref.watch(exportsProvider(widget.novelId)),
            onRetry: () => ref.invalidate(exportsProvider(widget.novelId)),
            skeleton: const SkeletonList(rows: 2, compact: true),
            empty: Text(l10n.exportsNone, style: theme.textTheme.muted),
            data: (context, exports) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final export in exports)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ShadCard(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                export.filename,
                                style: theme.textTheme.small,
                              ),
                              ShadBadge.outline(
                                child: Text(_formatName(export.format)),
                              ),
                              if (export.expired)
                                ShadBadge.destructive(
                                  child: Text(l10n.exportExpired),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.exportDetails(
                              formatCount(export.words, locale),
                              formatBytes(export.sizeBytes),
                            ),
                            style: theme.textTheme.muted,
                          ),
                          if (export.expiresAt != null && !export.expired)
                            Text(
                              l10n.exportExpires(
                                formatDateTime(export.expiresAt!, locale),
                              ),
                              style: theme.textTheme.muted,
                            ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: ShadButton.outline(
                              size: ShadButtonSize.sm,
                              onPressed: export.expired || _downloading != null
                                  ? null
                                  : () => _download(export),
                              child: Text(
                                _downloading == export.id
                                    ? l10n.exportDownloading
                                    : l10n.exportDownload,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
