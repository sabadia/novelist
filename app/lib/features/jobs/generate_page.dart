import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/core/branch.dart';
import 'package:novelist_app/core/ids.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/jobs/jobs_repository.dart';
import 'package:novelist_app/features/jobs/job_history.dart';
import 'package:novelist_app/features/jobs/start_widgets.dart';
import 'package:novelist_app/features/manuscript/manuscript_repository.dart';
import 'package:novelist_app/features/novels/novel_overview.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Starts a job that writes the prose of the outlined scenes.
class GeneratePage extends ConsumerStatefulWidget {
  const GeneratePage({super.key, required this.novelId});

  final String novelId;

  @override
  ConsumerState<GeneratePage> createState() => _GeneratePageState();
}

class _GeneratePageState extends ConsumerState<GeneratePage> {
  final _budget = TextEditingController();
  bool _all = true;
  final Set<int> _chosen = {};
  GenerateMode _mode = GenerateMode.autonomous;
  final Set<PauseAfter> _pauses = {PauseAfter.chapter};
  bool _forceEditor = false;
  bool _busy = false;
  bool _tried = false;
  AppError? _error;

  /// Kept while the form is unchanged; see the setup form.
  String? _key;

  @override
  void dispose() {
    _budget.dispose();
    super.dispose();
  }

  void _change(VoidCallback change) => setState(() {
    change();
    _key = null;
  });

  bool get _chaptersOk => _all || _chosen.isNotEmpty;
  bool get _pausesOk => _mode != GenerateMode.gated || _pauses.isNotEmpty;

  Future<void> _start() async {
    setState(() {
      _tried = true;
      _error = null;
    });
    final budget = _budget.text.trim();
    if (!_chaptersOk || !_pausesOk || !JobBudgetField.accepts(budget)) return;
    setState(() => _busy = true);
    try {
      final job = await ref
          .read(jobsRepositoryProvider)!
          .startGenerate(
            widget.novelId,
            chapters: _all ? null : (_chosen.toList()..sort()),
            mode: _mode,
            pauses: _pauses,
            forceEditor: _forceEditor,
            budgetUsd: budget.isEmpty ? null : budget,
            branch: ref.read(selectedBranchesProvider)[widget.novelId],
            idempotencyKey: _key ??= newIdempotencyKey(),
          );
      ref.invalidate(jobHistoryProvider(widget.novelId));
      ref.invalidate(novelStatsProvider(widget.novelId));
      if (mounted) {
        context.go('/novels/${widget.novelId}/jobs?job=${job.id}');
      }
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
    final session = ref.watch(sessionProvider).value;
    final canStart =
        session is SignedIn &&
        session.identity.can(Role.editor, novelId: widget.novelId);
    if (!canStart) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(l10n.setupViewerOnly, style: theme.textTheme.muted),
      );
    }
    return AsyncView<Outline>(
      value: ref.watch(outlineProvider(widget.novelId)),
      onRetry: () => ref.invalidate(outlineProvider(widget.novelId)),
      isEmpty: (o) => o.chapters.isEmpty,
      empty: EmptyState(
        message: l10n.generateNoChapters,
        action: ShadButton(
          onPressed: () => context.go('/novels/${widget.novelId}/setup'),
          child: Text(l10n.setupButton),
        ),
      ),
      data: (context, outline) => _form(context, outline.chapters.toList()),
    );
  }

  Widget _form(BuildContext context, List<ChapterView> chapters) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);

    Widget check(String label, bool value, ValueChanged<bool> onChanged) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: ShadSwitch(
              value: value,
              onChanged: (v) => _change(() => onChanged(v)),
              label: Text(label),
            ),
          ),
        );

    final modes = {
      GenerateMode.autonomous: (l10n.modeAutonomous, l10n.modeAutonomousHint),
      GenerateMode.gated: (l10n.modeGated, l10n.modeGatedHint),
      GenerateMode.cowrite: (l10n.modeCowrite, l10n.modeCowriteHint),
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.generateTitle, style: theme.textTheme.h4),
          const SizedBox(height: 4),
          Text(l10n.generateBody, style: theme.textTheme.muted),
          const StartWarnings(),
          const SizedBox(height: 16),
          check(l10n.generateAllChapters, _all, (v) => _all = v),
          if (!_all)
            // A novel can have hundreds of chapters: only those in view are built.
            SizedBox(
              height: math.min(chapters.length * 36.0, 288),
              child: ListView.builder(
                itemExtent: 36,
                itemCount: chapters.length,
                itemBuilder: (context, index) {
                  final chapter = chapters[index];
                  return Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ShadCheckbox(
                      value: _chosen.contains(chapter.ordinal),
                      onChanged: (v) => _change(
                        () => v
                            ? _chosen.add(chapter.ordinal)
                            : _chosen.remove(chapter.ordinal),
                      ),
                      label: Text(
                        l10n.generateChapterRow(
                          chapter.ordinal,
                          chapter.scenes
                              .where((s) => s.revisionId != null)
                              .length,
                          chapter.scenes.length,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          if (_tried && !_chaptersOk) ProblemLine(l10n.generatePickOne),
          const SizedBox(height: 12),
          Text(l10n.generateMode, style: theme.textTheme.small),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in modes.entries)
                (entry.key == _mode ? ShadButton.new : ShadButton.outline)(
                  size: ShadButtonSize.sm,
                  onPressed: () => _change(() => _mode = entry.key),
                  child: Text(entry.value.$1),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(modes[_mode]!.$2, style: theme.textTheme.muted),
          if (_mode == GenerateMode.gated) ...[
            const SizedBox(height: 12),
            for (final (pause, label) in [
              (PauseAfter.scene, l10n.gateAfterScene),
              (PauseAfter.chapter, l10n.gateAfterChapter),
            ])
              check(
                label,
                _pauses.contains(pause),
                (v) => v ? _pauses.add(pause) : _pauses.remove(pause),
              ),
            if (!_pausesOk) ProblemLine(l10n.generatePickGate),
          ],
          const SizedBox(height: 12),
          check(
            l10n.generateForceEditor,
            _forceEditor,
            (v) => _forceEditor = v,
          ),
          const SizedBox(height: 8),
          JobBudgetField(controller: _budget, onChanged: () => _change(() {})),
          if (_error != null) ...[
            const SizedBox(height: 12),
            ShadAlert.destructive(description: Text(errorText(l10n, _error!))),
          ],
          const SizedBox(height: 16),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ShadButton(
              onPressed: _busy || ref.watch(noModelsProvider) ? null : _start,
              child: Text(_busy ? l10n.setupStarting : l10n.generateStart),
            ),
          ),
        ],
      ),
    );
  }
}
