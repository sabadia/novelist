import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/core/branch.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/features/manuscript/paragraph_diff_view.dart';
import 'package:novelist_app/features/manuscript/manuscript_repository.dart';
import 'package:novelist_app/features/manuscript/paragraph_diff.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

typedef SceneKey = ({String novelId, String sceneId});

/// A scene's revisions, oldest first, on the selected branch.
final revisionsProvider = FutureProvider.family<List<RevisionInfo>, SceneKey>((
  ref,
  key,
) async {
  final repo = ref.watch(manuscriptRepositoryProvider);
  ref.watch(selectedBranchesProvider);
  if (repo == null) throw StateError('not signed in');
  try {
    return await repo.revisions(key.novelId, key.sceneId);
  } on AppError catch (error) {
    if (error.kind == AppErrorKind.notFound) return const [];
    rethrow;
  }
});

typedef RevisionKey = ({String novelId, String sceneId, String revisionId});

/// How a revision differs from the one before it.
final revisionDiffProvider = FutureProvider.family<DiffView, RevisionKey>((
  ref,
  key,
) async {
  final repo = ref.watch(manuscriptRepositoryProvider);
  if (repo == null) throw StateError('not signed in');
  return repo.diff(key.novelId, key.sceneId, key.revisionId);
});

/// The history of a scene: who wrote each revision, what changed, and a way to
/// go back to an earlier one (as a new revision, so nothing is lost).
class RevisionsPanel extends ConsumerStatefulWidget {
  const RevisionsPanel({
    super.key,
    required this.novelId,
    required this.sceneId,
    required this.canEdit,
    required this.dirty,
    required this.onRestore,
  });

  final String novelId;
  final String sceneId;
  final bool canEdit;

  /// Whether the editor holds unsaved changes; restoring would discard them.
  final ValueListenable<bool> dirty;
  final Future<void> Function(String revisionId) onRestore;

  @override
  ConsumerState<RevisionsPanel> createState() => _RevisionsPanelState();
}

class _RevisionsPanelState extends ConsumerState<RevisionsPanel> {
  String? _open;
  String? _restoring;
  AppError? _error;

  Future<void> _restore(String id) async {
    setState(() {
      _restoring = id;
      _error = null;
    });
    try {
      await widget.onRestore(id);
    } on AppError catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _restoring = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final key = (novelId: widget.novelId, sceneId: widget.sceneId);
    final revisions = ref.watch(revisionsProvider(key));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.historyTitle, style: theme.textTheme.large),
        const SizedBox(height: 8),
        if (_error != null) ...[
          ShadAlert.destructive(description: Text(errorText(l10n, _error!))),
          const SizedBox(height: 8),
        ],
        Expanded(
          child: AsyncView<List<RevisionInfo>>(
            value: revisions,
            onRetry: () => ref.invalidate(revisionsProvider(key)),
            empty: EmptyState(message: l10n.historyEmpty),
            data: (context, list) {
              final newestFirst = list.reversed.toList();
              return ValueListenableBuilder<bool>(
                valueListenable: widget.dirty,
                builder: (context, dirty, _) => ListView.separated(
                  itemCount: newestFirst.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final info = newestFirst[index];
                    return _RevisionTile(
                      novelId: widget.novelId,
                      info: info,
                      open: _open == info.id,
                      onToggle: () => setState(
                        () => _open = _open == info.id ? null : info.id,
                      ),
                      canRestore:
                          widget.canEdit &&
                          !info.isHead &&
                          !dirty &&
                          _restoring == null,
                      onRestore: () => _restore(info.id),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _RevisionTile extends ConsumerWidget {
  const _RevisionTile({
    required this.novelId,
    required this.info,
    required this.open,
    required this.onToggle,
    required this.canRestore,
    required this.onRestore,
  });

  final String novelId;
  final RevisionInfo info;
  final bool open;
  final VoidCallback onToggle;
  final bool canRestore;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final author = info.author == Author.human
        ? l10n.authorHuman
        : l10n.authorModel;
    return ShadCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(l10n.historyStep(info.step), style: theme.textTheme.small),
              ShadBadge.secondary(child: Text(author)),
              if (info.isHead) ShadBadge(child: Text(l10n.historyCurrent)),
              Text(l10n.words(info.words), style: theme.textTheme.muted),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: [
              ShadButton.outline(
                size: ShadButtonSize.sm,
                onPressed: onToggle,
                child: Text(
                  open ? l10n.historyHideChanges : l10n.historyShowChanges,
                ),
              ),
              if (!info.isHead)
                ShadButton.outline(
                  size: ShadButtonSize.sm,
                  onPressed: canRestore ? onRestore : null,
                  child: Text(l10n.historyRestore),
                ),
            ],
          ),
          if (open) _Changes(novelId: novelId, info: info),
        ],
      ),
    );
  }
}

class _Changes extends ConsumerWidget {
  const _Changes({required this.novelId, required this.info});

  final String novelId;
  final RevisionInfo info;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final key = (novelId: novelId, sceneId: info.sceneId, revisionId: info.id);
    final diff = ref.watch(revisionDiffProvider(key));
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: AsyncView<DiffView>(
        value: diff,
        onRetry: () => ref.invalidate(revisionDiffProvider(key)),
        skeleton: const SkeletonList(rows: 2, compact: true),
        isEmpty: (_) => false,
        data: (context, data) {
          final changes = [
            for (final c in data.changes)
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
          ];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (info.parentId == null)
                Text(l10n.historyFirst, style: theme.textTheme.muted)
              else if (data.unchanged)
                Text(l10n.historyNoChange, style: theme.textTheme.muted)
              else
                Text(
                  l10n.diffSummary(data.wordsAdded, data.wordsRemoved),
                  style: theme.textTheme.muted,
                ),
              const SizedBox(height: 8),
              ParagraphDiffView(changes: changes),
            ],
          );
        },
      ),
    );
  }
}
