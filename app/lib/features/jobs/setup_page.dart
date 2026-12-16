import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/core/format.dart';
import 'package:novelist_app/core/ids.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/jobs/jobs_repository.dart';
import 'package:novelist_app/features/jobs/jobs_section.dart';
import 'package:novelist_app/features/novels/novel_overview.dart';
import 'package:novelist_app/features/novels/novels_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The most chapters and scenes per chapter a setup job accepts.
const maxSetupChapters = 40;
const maxSetupScenes = 12;

/// Starts setup: the story bible, then the chapter outlines.
class SetupPage extends ConsumerStatefulWidget {
  const SetupPage({
    super.key,
    required this.novelId,
    required this.initialBrief,
  });

  final String novelId;

  /// The novel's premise, as a starting point for the brief.
  final String initialBrief;

  @override
  ConsumerState<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends ConsumerState<SetupPage> {
  late final _brief = TextEditingController(text: widget.initialBrief);
  final _chapters = TextEditingController(text: '3');
  final _scenes = TextEditingController(text: '3');
  final _budget = TextEditingController();
  bool _gateBible = false;
  bool _gateOutline = false;
  bool _busy = false;
  bool _tried = false;
  AppError? _error;

  /// Kept while the form is unchanged, so sending it again after a lost answer
  /// finds the same job instead of starting a second one.
  String? _key;

  @override
  void dispose() {
    _brief.dispose();
    _chapters.dispose();
    _scenes.dispose();
    _budget.dispose();
    super.dispose();
  }

  void _changed() => setState(() => _key = null);

  int? _count(TextEditingController field, int max) {
    final value = int.tryParse(field.text.trim());
    return value != null && value >= 1 && value <= max ? value : null;
  }

  Future<void> _start() async {
    setState(() {
      _tried = true;
      _error = null;
    });
    final brief = _brief.text.trim();
    final chapters = _count(_chapters, maxSetupChapters);
    final scenes = _count(_scenes, maxSetupScenes);
    final budget = _budget.text.trim();
    final max = ref.read(limitsProvider)['job_brief'];
    if (brief.isEmpty ||
        brief.runes.length > max ||
        chapters == null ||
        scenes == null ||
        (budget.isNotEmpty && !isValidUsdLimit(budget))) {
      return;
    }
    setState(() => _busy = true);
    try {
      final job = await ref
          .read(jobsRepositoryProvider)!
          .startSetup(
            widget.novelId,
            brief: brief,
            chapters: chapters,
            scenesPerChapter: scenes,
            gateBible: _gateBible,
            gateOutline: _gateOutline,
            budgetUsd: budget.isEmpty ? null : budget,
            idempotencyKey: _key ??= newIdempotencyKey(),
          );
      ref.invalidate(latestJobProvider(widget.novelId));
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
    final noModels =
        ref.watch(serverInfoProvider).value?.modelsConfigured == false;
    final noWorker = ref.watch(workerAliveProvider).value == false;
    final max = ref.watch(limitsProvider)['job_brief'];
    final length = _brief.text.runes.length;

    Widget problem(String text) => Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        text,
        style: theme.textTheme.small.copyWith(
          color: theme.colorScheme.destructive,
        ),
      ),
    );

    Widget count(String label, TextEditingController field, int most) =>
        SizedBox(
          width: 220,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(label, style: theme.textTheme.small),
              const SizedBox(height: 6),
              ShadInput(
                controller: field,
                keyboardType: TextInputType.number,
                onChanged: (_) => _changed(),
              ),
              if (_count(field, most) == null)
                problem(l10n.numberRange(1, most)),
            ],
          ),
        );

    Widget gate(String label, bool value, ValueChanged<bool> onChanged) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: ShadSwitch(
              value: value,
              onChanged: (v) {
                onChanged(v);
                _changed();
              },
              label: Text(label),
            ),
          ),
        );

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.setupTitle, style: theme.textTheme.h4),
          const SizedBox(height: 4),
          Text(l10n.setupBody, style: theme.textTheme.muted),
          if (noModels) ...[
            const SizedBox(height: 12),
            ShadAlert.destructive(description: Text(l10n.noModels)),
          ],
          if (noWorker) ...[
            const SizedBox(height: 12),
            ShadAlert(description: Text(l10n.noWorker)),
          ],
          const SizedBox(height: 16),
          Text(l10n.setupBriefLabel, style: theme.textTheme.small),
          const SizedBox(height: 6),
          ShadTextarea(
            controller: _brief,
            minHeight: 140,
            maxHeight: 320,
            onChanged: (_) => _changed(),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              l10n.charCount(length, max),
              style: theme.textTheme.muted,
            ),
          ),
          if (_tried && _brief.text.trim().isEmpty) problem(l10n.fieldRequired),
          if (length > max) problem(l10n.fieldTooLong(max, length)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            children: [
              count(l10n.setupChapters, _chapters, maxSetupChapters),
              count(l10n.setupScenes, _scenes, maxSetupScenes),
            ],
          ),
          const SizedBox(height: 16),
          gate(l10n.setupGateBible, _gateBible, (v) => _gateBible = v),
          gate(l10n.setupGateOutline, _gateOutline, (v) => _gateOutline = v),
          const SizedBox(height: 8),
          Text(l10n.jobBudgetLabel, style: theme.textTheme.small),
          const SizedBox(height: 6),
          ShadInput(controller: _budget, onChanged: (_) => _changed()),
          if (_budget.text.trim().isNotEmpty && !isValidUsdLimit(_budget.text))
            problem(l10n.moneyInvalid),
          if (_error != null) ...[
            const SizedBox(height: 12),
            ShadAlert.destructive(description: Text(errorText(l10n, _error!))),
          ],
          const SizedBox(height: 16),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ShadButton(
              onPressed: _busy || noModels ? null : _start,
              child: Text(_busy ? l10n.setupStarting : l10n.setupStart),
            ),
          ),
        ],
      ),
    );
  }
}
