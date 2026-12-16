import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/core/format.dart';
import 'package:novelist_app/core/ids.dart';
import 'package:novelist_app/features/manuscript/manuscript_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Starts the job that brings the story's facts in line with a scene a person
/// changed. The idempotency key is made once, so pressing the button twice
/// cannot start two jobs.
Future<void> showReviseDialog(
  BuildContext context, {
  required String novelId,
  required String sceneId,
}) {
  return showShadDialog<void>(
    context: context,
    builder: (_) => _ReviseDialog(novelId: novelId, sceneId: sceneId),
  );
}

class _ReviseDialog extends ConsumerStatefulWidget {
  const _ReviseDialog({required this.novelId, required this.sceneId});

  final String novelId;
  final String sceneId;

  @override
  ConsumerState<_ReviseDialog> createState() => _ReviseDialogState();
}

class _ReviseDialogState extends ConsumerState<_ReviseDialog> {
  final _budget = TextEditingController();
  final _key = newIdempotencyKey();
  bool _busy = false;
  bool _started = false;
  AppError? _error;

  @override
  void dispose() {
    _budget.dispose();
    super.dispose();
  }

  bool get _budgetOk =>
      _budget.text.trim().isEmpty || isValidUsdLimit(_budget.text);

  Future<void> _start() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(manuscriptRepositoryProvider)!
          .startRevise(
            widget.novelId,
            widget.sceneId,
            budgetUsd: _budget.text.trim().isEmpty ? null : _budget.text.trim(),
            idempotencyKey: _key,
          );
      if (mounted) setState(() => _started = true);
    } on AppError catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    return ShadDialog(
      title: Text(l10n.reviseTitle),
      description: Text(l10n.reviseBody),
      constraints: const BoxConstraints(maxWidth: 520),
      actions: [
        ShadButton.ghost(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(_started ? l10n.close : l10n.cancel),
        ),
        if (!_started)
          ShadButton(
            onPressed: _busy || !_budgetOk ? null : _start,
            child: Text(_busy ? l10n.reviseStarting : l10n.reviseStart),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_started)
            ShadAlert(description: Text(l10n.reviseStarted))
          else ...[
            Text(l10n.reviseBudgetLabel, style: theme.textTheme.small),
            const SizedBox(height: 6),
            ShadInput(controller: _budget, onChanged: (_) => setState(() {})),
            if (!_budgetOk) ...[
              const SizedBox(height: 4),
              Text(
                l10n.moneyInvalid,
                style: theme.textTheme.small.copyWith(
                  color: theme.colorScheme.destructive,
                ),
              ),
            ],
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            ShadAlert.destructive(
              description: Text(
                _error!.kind == AppErrorKind.conflict
                    ? l10n.errJobRunning
                    : errorText(l10n, _error!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
