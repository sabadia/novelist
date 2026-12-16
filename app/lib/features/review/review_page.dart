import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/core/ids.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/canon/canon_text.dart';
import 'package:novelist_app/features/jobs/job_history.dart';
import 'package:novelist_app/features/jobs/start_widgets.dart';
import 'package:novelist_app/features/review/repair_dialog.dart';
import 'package:novelist_app/features/review/review_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// What an edit left out of step, and the repairs proposed for it.
class ReviewPage extends ConsumerStatefulWidget {
  const ReviewPage({super.key, required this.novelId});

  final String novelId;

  @override
  ConsumerState<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends ConsumerState<ReviewPage> {
  /// Scenes left out of the next repair job (all are chosen at first).
  final Set<String> _skipped = {};
  final _budget = TextEditingController();
  bool _allRepairs = false;
  bool _busy = false;
  AppError? _error;
  String? _key;

  @override
  void dispose() {
    _budget.dispose();
    super.dispose();
  }

  Future<void> _propose(List<String> scenes) async {
    final budget = _budget.text.trim();
    if (scenes.isEmpty || !JobBudgetField.accepts(budget)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final job = await ref
          .read(reviewRepositoryProvider)!
          .startRepair(
            widget.novelId,
            sceneIds: scenes,
            budgetUsd: budget.isEmpty ? null : budget,
            idempotencyKey: _key ??= newIdempotencyKey(),
          );
      ref.invalidate(jobHistoryProvider(widget.novelId));
      if (mounted) {
        context.go('/novels/${widget.novelId}/jobs?job=${job.id}');
      }
    } on AppError catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _dismiss(String sceneId) async {
    setState(() => _error = null);
    try {
      await ref
          .read(reviewRepositoryProvider)!
          .dismiss(widget.novelId, sceneId);
    } on AppError catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      ref.invalidate(impactProvider(widget.novelId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final session = ref.watch(sessionProvider).value;
    final canEdit =
        session is SignedIn &&
        session.identity.can(Role.editor, novelId: widget.novelId);
    final impact = ref.watch(impactProvider(widget.novelId));
    final repairsKey = (novelId: widget.novelId, all: _allRepairs);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.impactTitle, style: theme.textTheme.h4),
          const SizedBox(height: 4),
          Text(l10n.impactHint, style: theme.textTheme.muted),
          const SizedBox(height: 12),
          if (_error != null) ...[
            ShadAlert.destructive(description: Text(errorText(l10n, _error!))),
            const SizedBox(height: 8),
          ],
          AsyncView<Impact>(
            value: impact,
            onRetry: () => ref.invalidate(impactProvider(widget.novelId)),
            skeleton: const SkeletonList(rows: 2, compact: true),
            isEmpty: (i) => i.scenes.isEmpty,
            empty: Text(l10n.impactNone, style: theme.textTheme.muted),
            data: (context, found) {
              final chosen = [
                for (final scene in found.scenes)
                  if (!_skipped.contains(scene.sceneId)) scene.sceneId,
              ];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final scene in found.scenes)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _StaleScene(
                        novelId: widget.novelId,
                        scene: scene,
                        chosen: !_skipped.contains(scene.sceneId),
                        canEdit: canEdit,
                        onChoose: (value) => setState(() {
                          _key = null;
                          value
                              ? _skipped.remove(scene.sceneId)
                              : _skipped.add(scene.sceneId);
                        }),
                        onDismiss: () => _dismiss(scene.sceneId),
                      ),
                    ),
                  if (canEdit) ...[
                    const SizedBox(height: 4),
                    Text(l10n.repairProposeHint, style: theme.textTheme.muted),
                    const StartWarnings(),
                    const SizedBox(height: 8),
                    JobBudgetField(
                      controller: _budget,
                      onChanged: () => setState(() => _key = null),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: ShadButton(
                        onPressed:
                            _busy ||
                                chosen.isEmpty ||
                                ref.watch(noModelsProvider)
                            ? null
                            : () => _propose(chosen),
                        child: Text(l10n.repairPropose(chosen.length)),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 28),
          Text(l10n.repairsTitle, style: theme.textTheme.h4),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ShadSwitch(
              value: _allRepairs,
              onChanged: (v) => setState(() => _allRepairs = v),
              label: Text(l10n.repairsShowAll),
            ),
          ),
          const SizedBox(height: 8),
          AsyncView<List<RepairView>>(
            value: ref.watch(repairsProvider(repairsKey)),
            onRetry: () => ref.invalidate(repairsProvider(repairsKey)),
            skeleton: const SkeletonList(rows: 2, compact: true),
            empty: Text(l10n.repairsNone, style: theme.textTheme.muted),
            data: (context, repairs) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final repair in repairs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _Repair(
                      novelId: widget.novelId,
                      repair: repair,
                      canEdit: canEdit,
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

class _StaleScene extends StatelessWidget {
  const _StaleScene({
    required this.novelId,
    required this.scene,
    required this.chosen,
    required this.canEdit,
    required this.onChoose,
    required this.onDismiss,
  });

  final String novelId;
  final StaleSceneView scene;
  final bool chosen;
  final bool canEdit;
  final ValueChanged<bool> onChoose;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    String reason(ReasonView r) {
      final name = r.entityName ?? l10n.impactDeletedEntry;
      return r.kind == ReasonKind.changedFact && r.predicate != null
          ? l10n.impactChanged(name, predicateText(r.predicate!))
          : l10n.impactMentions(name);
    }

    return ShadCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (canEdit) ...[
                ShadCheckbox(value: chosen, onChanged: onChoose),
                const SizedBox(width: 8),
              ],
              Text(
                l10n.repairScene(scene.ordinal),
                style: theme.textTheme.large,
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (final r in scene.reasons)
            Text(reason(r), style: theme.textTheme.small),
          for (final ordinal in {for (final c in scene.causedBy) ?c.ordinal})
            Text(l10n.impactCause(ordinal), style: theme.textTheme.muted),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ShadButton.outline(
                size: ShadButtonSize.sm,
                onPressed: () => context.go(
                  canEdit
                      ? '/novels/$novelId/write?scene=${scene.sceneId}'
                      : '/novels/$novelId/read?scene=${scene.sceneId}',
                ),
                child: Text(l10n.impactOpen),
              ),
              if (canEdit)
                ShadButton.ghost(
                  size: ShadButtonSize.sm,
                  onPressed: onDismiss,
                  child: Text(l10n.impactFine),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Repair extends StatelessWidget {
  const _Repair({
    required this.novelId,
    required this.repair,
    required this.canEdit,
  });

  final String novelId;
  final RepairView repair;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final status = repair.status;
    return ShadCard(
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 10,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            l10n.repairScene(repair.sceneOrdinal),
            style: theme.textTheme.small,
          ),
          ShadBadge.secondary(
            child: Text(
              status == RepairStatus.approved
                  ? l10n.repairApproved
                  : status == RepairStatus.rejected
                  ? l10n.repairRejected
                  : status == RepairStatus.superseded
                  ? l10n.repairSuperseded
                  : l10n.repairProposed,
            ),
          ),
          Text(l10n.words(repair.words), style: theme.textTheme.muted),
          Text(
            repair.unresolved == 0
                ? l10n.repairClean
                : l10n.repairUnresolved(repair.unresolved),
            style: theme.textTheme.muted,
          ),
          ShadButton.outline(
            size: ShadButtonSize.sm,
            onPressed: () => showRepairDialog(
              context,
              novelId: novelId,
              repairId: repair.id,
              canDecide: canEdit,
            ),
            child: Text(l10n.repairReview),
          ),
        ],
      ),
    );
  }
}
