import 'package:flutter/widgets.dart';
import 'package:novelist_app/features/manuscript/paragraph_diff.dart';
import 'package:novelist_app/features/manuscript/paragraph_diff_view.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

enum ConflictChoice { keepMine, takeTheirs, keepEditing }

/// Shown when a save is refused because the scene changed while it was being
/// edited. [theirs] is null while their version is still loading.
Future<ConflictChoice?> showConflictDialog(
  BuildContext context, {
  required String mine,
  required Future<String> theirs,
}) {
  return showShadDialog<ConflictChoice>(
    context: context,
    builder: (_) => _ConflictDialog(mine: mine, theirs: theirs),
  );
}

class _ConflictDialog extends StatelessWidget {
  const _ConflictDialog({required this.mine, required this.theirs});

  final String mine;
  final Future<String> theirs;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    return FutureBuilder<String>(
      future: theirs,
      builder: (context, snapshot) {
        final ready = snapshot.hasData;
        final changes = ready
            ? diffText(snapshot.data!, mine).changes
            : const <TextChange>[];
        void pick(ConflictChoice choice) => Navigator.of(context).pop(choice);
        return ShadDialog(
          title: Text(l10n.conflictTitle),
          description: Text(l10n.conflictBody),
          constraints: const BoxConstraints(maxWidth: 640),
          scrollable: true,
          actions: [
            ShadButton.ghost(
              onPressed: () => pick(ConflictChoice.keepEditing),
              child: Text(l10n.conflictKeepEditing),
            ),
            ShadButton.outline(
              onPressed: ready ? () => pick(ConflictChoice.takeTheirs) : null,
              child: Text(l10n.conflictTakeTheirs),
            ),
            ShadButton(
              onPressed: ready ? () => pick(ConflictChoice.keepMine) : null,
              child: Text(l10n.conflictKeepMine),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!ready)
                Text(
                  snapshot.hasError ? '' : l10n.conflictLoading,
                  style: theme.textTheme.muted,
                )
              else
                ParagraphDiffView(changes: changes),
              const SizedBox(height: 12),
              Text(l10n.conflictKeepMineNote, style: theme.textTheme.muted),
              Text(l10n.conflictTakeTheirsNote, style: theme.textTheme.muted),
            ],
          ),
        );
      },
    );
  }
}
