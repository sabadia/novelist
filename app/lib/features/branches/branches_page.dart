import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/core/branch.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/branches/branches_repository.dart';
import 'package:novelist_app/features/jobs/start_widgets.dart';
import 'package:novelist_app/features/manuscript/manuscript_repository.dart';
import 'package:novelist_app/features/manuscript/paragraph_diff.dart';
import 'package:novelist_app/features/manuscript/paragraph_diff_view.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The branches of a novel: switching, forking and comparing a scene.
class BranchesPage extends ConsumerWidget {
  const BranchesPage({super.key, required this.novelId});

  final String novelId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final session = ref.watch(sessionProvider).value;
    final canEdit =
        session is SignedIn &&
        session.identity.can(Role.editor, novelId: novelId);
    final current = ref.watch(selectedBranchesProvider)[novelId] ?? 'main';
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.branchesHint, style: theme.textTheme.muted),
          const SizedBox(height: 12),
          AsyncView<List<BranchView>>(
            value: ref.watch(branchesProvider(novelId)),
            onRetry: () => ref.invalidate(branchesProvider(novelId)),
            skeleton: const SkeletonList(rows: 2, compact: true),
            isEmpty: (_) => false,
            data: (context, branches) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final branch in branches)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _Branch(
                      novelId: novelId,
                      branch: branch,
                      current: branch.name == current,
                    ),
                  ),
                if (canEdit) ...[
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ShadButton.outline(
                      onPressed: () => showShadDialog<void>(
                        context: context,
                        builder: (_) => _ForkDialog(
                          novelId: novelId,
                          branches: [for (final b in branches) b.name],
                          from: current,
                        ),
                      ),
                      child: Text(l10n.branchFork),
                    ),
                  ),
                ],
                if (branches.length > 1) ...[
                  const SizedBox(height: 28),
                  _Compare(
                    novelId: novelId,
                    branches: [for (final b in branches) b.name],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Branch extends ConsumerWidget {
  const _Branch({
    required this.novelId,
    required this.branch,
    required this.current,
  });

  final String novelId;
  final BranchView branch;
  final bool current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final forkedAt = branch.forkedAtScene;
    return ShadCard(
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
                branch.name == 'main' ? l10n.branchMain : branch.name,
                style: theme.textTheme.large,
              ),
              if (current) ShadBadge(child: Text(l10n.branchCurrent)),
            ],
          ),
          if (branch.parent != null)
            Text(
              '${l10n.branchFrom(branch.parent!)}. '
              '${forkedAt == null ? l10n.branchSharesAll : l10n.branchShares(forkedAt)}',
              style: theme.textTheme.muted,
            ),
          Text(
            l10n.branchScenes(branch.scenesWithProse),
            style: theme.textTheme.muted,
          ),
          if (!current) ...[
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ShadButton.outline(
                size: ShadButtonSize.sm,
                onPressed: () => ref
                    .read(selectedBranchesProvider.notifier)
                    .select(novelId, branch.name),
                child: Text(l10n.branchSwitch),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

final _branchName = RegExp(r'^[A-Za-z0-9][A-Za-z0-9._-]{0,63}$');

class _ForkDialog extends ConsumerStatefulWidget {
  const _ForkDialog({
    required this.novelId,
    required this.branches,
    required this.from,
  });

  final String novelId;
  final List<String> branches;
  final String from;

  @override
  ConsumerState<_ForkDialog> createState() => _ForkDialogState();
}

class _ForkDialogState extends ConsumerState<_ForkDialog> {
  final _name = TextEditingController();
  final _at = TextEditingController();
  late String _from = widget.from;
  bool _busy = false;
  bool _tried = false;
  AppError? _error;

  @override
  void dispose() {
    _name.dispose();
    _at.dispose();
    super.dispose();
  }

  /// The scene typed, or null for all; -1 when it is not a number.
  int? get _atScene {
    final typed = _at.text.trim();
    if (typed.isEmpty) return null;
    final number = int.tryParse(typed);
    return number != null && number >= 0 ? number : -1;
  }

  Future<void> _fork() async {
    setState(() {
      _tried = true;
      _error = null;
    });
    final name = _name.text.trim();
    final at = _atScene;
    if (!_branchName.hasMatch(name) || at == -1) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(branchesRepositoryProvider)!
          .fork(
            widget.novelId,
            name: name,
            from: _from == 'main' ? null : _from,
            atScene: at,
          );
      ref.invalidate(branchesProvider(widget.novelId));
      ref.read(selectedBranchesProvider.notifier).select(widget.novelId, name);
      if (mounted) Navigator.of(context).pop();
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
    final name = _name.text.trim();
    return ShadDialog(
      title: Text(l10n.branchFork),
      constraints: const BoxConstraints(maxWidth: 520),
      scrollable: true,
      actions: [
        ShadButton.ghost(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        ShadButton(
          onPressed: _busy ? null : _fork,
          child: Text(_busy ? l10n.creating : l10n.branchFork),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.branchNameLabel, style: theme.textTheme.small),
          const SizedBox(height: 4),
          ShadInput(controller: _name, onChanged: (_) => setState(() {})),
          if ((_tried || name.isNotEmpty) && !_branchName.hasMatch(name))
            ProblemLine(l10n.branchNameInvalid),
          const SizedBox(height: 12),
          Text(l10n.branchFromLabel, style: theme.textTheme.small),
          const SizedBox(height: 4),
          ShadSelect<String>(
            key: const ValueKey('fork-from'),
            minWidth: 240,
            initialValue: _from,
            onChanged: (v) => setState(() => _from = v ?? _from),
            selectedOptionBuilder: (context, v) =>
                Text(v == 'main' ? l10n.branchMain : v),
            options: [
              for (final branch in widget.branches)
                ShadOption(
                  value: branch,
                  child: Text(branch == 'main' ? l10n.branchMain : branch),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(l10n.branchAtLabel, style: theme.textTheme.small),
          const SizedBox(height: 4),
          ShadInput(
            controller: _at,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
          if (_atScene == -1) ProblemLine(l10n.storySceneNumber(0)),
          if (_error != null) ...[
            const SizedBox(height: 12),
            ShadAlert.destructive(description: Text(errorText(l10n, _error!))),
          ],
        ],
      ),
    );
  }
}

class _Compare extends ConsumerStatefulWidget {
  const _Compare({required this.novelId, required this.branches});

  final String novelId;
  final List<String> branches;

  @override
  ConsumerState<_Compare> createState() => _CompareState();
}

class _CompareState extends ConsumerState<_Compare> {
  final _scene = TextEditingController();
  late String _left = widget.branches.first;
  late String _right = widget.branches.last;
  bool _busy = false;
  TextDiff? _diff;
  String? _problem;

  @override
  void dispose() {
    _scene.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final number = int.tryParse(_scene.text.trim());
    final l10n = context.l10n;
    setState(() {
      _problem = null;
      _diff = null;
      _busy = true;
    });
    try {
      // The outline names the scenes by their numbers.
      final outline = await ref
          .read(manuscriptRepositoryProvider)!
          .outline(widget.novelId);
      SceneSummary? found;
      for (final chapter in outline.chapters) {
        for (final scene in chapter.scenes) {
          if (scene.ordinal == number) found = scene;
        }
      }
      if (found == null) {
        if (mounted) setState(() => _problem = l10n.compareNoScene);
        return;
      }
      final repo = ref.read(branchesRepositoryProvider)!;
      final texts = await Future.wait([
        for (final branch in [_left, _right])
          repo.sceneText(
            widget.novelId,
            found.id,
            branch: branch == 'main' ? null : branch,
          ),
      ]);
      if (mounted) setState(() => _diff = diffText(texts[0], texts[1]));
    } on AppError catch (error) {
      if (mounted) setState(() => _problem = errorText(l10n, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final diff = _diff;

    Widget side(
      String key,
      String label,
      String value,
      ValueChanged<String> set,
    ) => SizedBox(
      width: 220,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: theme.textTheme.small),
          const SizedBox(height: 4),
          ShadSelect<String>(
            key: ValueKey(key),
            minWidth: 220,
            initialValue: value,
            onChanged: (v) => setState(() {
              if (v != null) set(v);
              _diff = null;
            }),
            selectedOptionBuilder: (context, v) =>
                Text(v == 'main' ? l10n.branchMain : v),
            options: [
              for (final branch in widget.branches)
                ShadOption(
                  value: branch,
                  child: Text(branch == 'main' ? l10n.branchMain : branch),
                ),
            ],
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.compareTitle, style: theme.textTheme.h4),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            SizedBox(
              width: 160,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.compareScene, style: theme.textTheme.small),
                  const SizedBox(height: 4),
                  ShadInput(
                    controller: _scene,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() => _diff = null),
                  ),
                ],
              ),
            ),
            side('compare-left', l10n.compareLeft, _left, (v) => _left = v),
            side('compare-right', l10n.compareRight, _right, (v) => _right = v),
            ShadButton(
              onPressed: _busy ? null : _run,
              child: Text(l10n.compareRun),
            ),
          ],
        ),
        if (_problem != null) ...[
          const SizedBox(height: 8),
          Text(_problem!, style: theme.textTheme.small),
        ],
        if (diff != null) ...[
          const SizedBox(height: 12),
          Text(
            diff.identical
                ? l10n.compareSame
                : l10n.diffSummary(diff.wordsAdded, diff.wordsRemoved),
            style: theme.textTheme.muted,
          ),
          const SizedBox(height: 8),
          if (!diff.identical) ParagraphDiffView(changes: diff.changes),
        ],
      ],
    );
  }
}
