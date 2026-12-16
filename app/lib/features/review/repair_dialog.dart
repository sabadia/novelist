import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/design/typography.dart';
import 'package:novelist_app/features/manuscript/manuscript_repository.dart';
import 'package:novelist_app/features/manuscript/paragraph_diff.dart';
import 'package:novelist_app/features/manuscript/paragraph_diff_view.dart';
import 'package:novelist_app/features/manuscript/reader_page.dart';
import 'package:novelist_app/features/review/review_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// A proposed repair: what it changes, and the choice to publish or reject it.
Future<void> showRepairDialog(
  BuildContext context, {
  required String novelId,
  required String repairId,
  required bool canDecide,
}) => showShadDialog<void>(
  context: context,
  builder: (_) =>
      _RepairDialog(novelId: novelId, repairId: repairId, canDecide: canDecide),
);

class _RepairDialog extends ConsumerStatefulWidget {
  const _RepairDialog({
    required this.novelId,
    required this.repairId,
    required this.canDecide,
  });

  final String novelId;
  final String repairId;
  final bool canDecide;

  @override
  ConsumerState<_RepairDialog> createState() => _RepairDialogState();
}

class _RepairDialogState extends ConsumerState<_RepairDialog> {
  bool _whole = false;
  bool _busy = false;
  AppError? _error;

  Future<void> _decide({required bool approve}) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final repo = ref.read(reviewRepositoryProvider)!;
    try {
      if (approve) {
        await repo.approve(widget.novelId, widget.repairId);
      } else {
        await repo.reject(widget.novelId, widget.repairId);
      }
      _refresh();
      if (mounted) Navigator.of(context).pop();
    } on AppError catch (error) {
      _refresh();
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// A published repair changes the prose, the review list and the outline.
  void _refresh() {
    ref.invalidate(repairsProvider);
    ref.invalidate(repairDetailProvider);
    ref.invalidate(impactProvider(widget.novelId));
    ref.invalidate(outlineProvider(widget.novelId));
    ref.invalidate(sceneTextProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final key = (novelId: widget.novelId, id: widget.repairId);
    final detail = ref.watch(repairDetailProvider(key));
    final undecided = detail.value?.status == RepairStatus.proposed;
    return ShadDialog(
      title: Text(
        detail.value == null
            ? l10n.repairReview
            : l10n.repairScene(detail.value!.sceneOrdinal),
      ),
      constraints: const BoxConstraints(maxWidth: 680),
      scrollable: true,
      actions: [
        ShadButton.ghost(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
        if (widget.canDecide && undecided) ...[
          ShadButton.outline(
            onPressed: _busy ? null : () => _decide(approve: false),
            child: Text(l10n.repairReject),
          ),
          ShadButton(
            onPressed: _busy ? null : () => _decide(approve: true),
            child: Text(l10n.repairApprove),
          ),
        ],
      ],
      child: AsyncView<RepairDetail>(
        value: detail,
        onRetry: () => ref.invalidate(repairDetailProvider(key)),
        skeleton: const SkeletonList(rows: 3, compact: true),
        isEmpty: (_) => false,
        data: (context, repair) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.diffSummary(repair.wordsAdded, repair.wordsRemoved),
              style: theme.textTheme.muted,
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ShadButton.link(
                padding: EdgeInsets.zero,
                onPressed: () => setState(() => _whole = !_whole),
                child: Text(_whole ? l10n.repairChanges : l10n.repairFullText),
              ),
            ),
            if (_whole)
              Text(
                repair.text,
                style: proseStyle(
                  fontSize: 16,
                  color: theme.colorScheme.foreground,
                ),
              )
            else
              ParagraphDiffView(
                changes: [
                  for (final c in repair.changes)
                    TextChange(
                      switch (c.op) {
                        ChangeViewOpEnum.insert => ChangeOp.insert,
                        ChangeViewOpEnum.delete => ChangeOp.delete,
                        ChangeViewOpEnum.replace => ChangeOp.replace,
                        _ => ChangeOp.equal,
                      },
                      c.before.toList(),
                      c.after.toList(),
                    ),
                ],
              ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              ShadAlert.destructive(
                description: Text(errorText(l10n, _error!)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
