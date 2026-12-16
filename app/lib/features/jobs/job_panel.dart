import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/core/format.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/jobs/job_controller.dart';
import 'package:novelist_app/features/jobs/job_text.dart';
import 'package:novelist_app/features/jobs/jobs_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// What one job has spent; read again whenever the job's status changes.
final jobUsageProvider = FutureProvider.autoDispose.family<UsageView?, String>((
  ref,
  jobId,
) async {
  final repo = ref.watch(jobsRepositoryProvider);
  ref.watch(jobControllerProvider(jobId).select((s) => s.value?.job.status));
  if (repo == null) return null;
  try {
    return await repo.usage(jobId);
  } on AppError {
    return null; // the number is a help, not a reason to hide the job
  }
});

const _finished = {JobStatus.succeeded, JobStatus.failed, JobStatus.cancelled};

/// One job: what it is doing, what it needs from the person, and what has
/// happened so far.
class JobPanel extends ConsumerStatefulWidget {
  const JobPanel({super.key, required this.novelId, required this.jobId});

  final String novelId;
  final String jobId;

  @override
  ConsumerState<JobPanel> createState() => _JobPanelState();
}

class _JobPanelState extends ConsumerState<JobPanel> {
  bool _busy = false;
  AppError? _error;

  Future<void> _act(Future<void> Function(JobController job) action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action(ref.read(jobControllerProvider(widget.jobId).notifier));
    } on AppError catch (error) {
      if (mounted) setState(() => _error = error);
      // The job may have moved on, which is often why it was refused.
      if (mounted) {
        await ref.read(jobControllerProvider(widget.jobId).notifier).refresh();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _confirm({
    required String title,
    required String body,
    required String yes,
    required String no,
  }) async {
    final answer = await showShadDialog<bool>(
      context: context,
      builder: (context) => ShadDialog.alert(
        // Room for two long labels side by side (Bangla runs longer).
        constraints: const BoxConstraints(maxWidth: 560),
        title: Text(title),
        description: Text(body),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(no),
          ),
          ShadButton.destructive(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(yes),
          ),
        ],
      ),
    );
    return answer ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(jobControllerProvider(widget.jobId));
    final session = ref.watch(sessionProvider).value;
    final canSteer =
        session is SignedIn &&
        session.identity.can(Role.editor, novelId: widget.novelId);
    return AsyncView<JobState>(
      value: value,
      onRetry: () => ref.invalidate(jobControllerProvider(widget.jobId)),
      isEmpty: (_) => false,
      data: (context, state) => _view(context, state, canSteer),
    );
  }

  Widget _view(BuildContext context, JobState state, bool canSteer) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final job = state.job;
    final finished = _finished.contains(job.status);
    final usage = ref.watch(jobUsageProvider(widget.jobId)).value;
    final noWorker =
        job.status == JobStatus.queued &&
        ref.watch(workerAliveProvider).value == false;

    final header = <Widget>[
      Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            l10n.jobTitle(jobKindText(l10n, job.kind)),
            style: theme.textTheme.h4,
          ),
          job.status == JobStatus.failed
              ? ShadBadge.destructive(
                  child: Text(jobStatusText(l10n, job.status)),
                )
              : ShadBadge.secondary(
                  child: Text(jobStatusText(l10n, job.status)),
                ),
          Text(_liveText(l10n, state.live), style: theme.textTheme.muted),
        ],
      ),
      if (usage != null) ...[
        const SizedBox(height: 4),
        Text(
          l10n.jobSpent(formatUsd(usage.totalUsd)),
          style: theme.textTheme.muted,
        ),
      ],
      if (noWorker) ...[
        const SizedBox(height: 12),
        ShadAlert(description: Text(l10n.noWorker)),
      ],
      if (state.followError != null) ...[
        const SizedBox(height: 12),
        ShadAlert.destructive(description: Text(l10n.liveRefused)),
      ],
      if (job.status == JobStatus.failed && job.errorCode != null) ...[
        const SizedBox(height: 12),
        ShadAlert.destructive(
          description: Text(jobErrorText(l10n, job.errorCode!)),
        ),
      ],
      if (job.status == JobStatus.waitingForApproval) ...[
        const SizedBox(height: 12),
        _Gate(
          novelId: widget.novelId,
          gate: job.waitingGate,
          sent: state.answeredGate != null,
          canSteer: canSteer,
          busy: _busy,
          onApprove: (gate) => _act((j) => j.answer(gate, approved: true)),
          onDecline: (gate) async {
            if (await _confirm(
              title: l10n.declineTitle,
              body: l10n.declineBody,
              yes: l10n.gateDecline,
              no: l10n.cancel,
            )) {
              await _act((j) => j.answer(gate, approved: false));
            }
          },
        ),
      ],
      if (job.status == JobStatus.pausedForBudget) ...[
        const SizedBox(height: 12),
        _Budget(
          spent: usage == null ? '—' : formatUsd(usage.totalUsd),
          novelId: widget.novelId,
          canSteer: canSteer,
          busy: _busy,
          onRaise: (usd) => _act((j) => j.raiseBudget(usd)),
        ),
      ],
      if (_error != null) ...[
        const SizedBox(height: 12),
        ShadAlert.destructive(description: Text(errorText(l10n, _error!))),
      ],
      if (canSteer) ...[
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            if (job.status == JobStatus.failed)
              ShadButton(
                onPressed: _busy ? null : () => _act((j) => j.resume()),
                child: Text(l10n.jobResume),
              ),
            if (!finished)
              ShadButton.outline(
                onPressed: _busy
                    ? null
                    : () async {
                        if (await _confirm(
                          title: l10n.jobCancelTitle,
                          body: l10n.jobCancelBody,
                          yes: l10n.jobCancelConfirm,
                          no: l10n.jobKeep,
                        )) {
                          await _act((j) => j.cancel());
                        }
                      },
                child: Text(l10n.jobCancel),
              ),
          ],
        ),
      ],
      if (job.kind == JobKind.export_ && job.status == JobStatus.succeeded) ...[
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ShadButton(
            onPressed: () => context.go('/novels/${widget.novelId}/exports'),
            child: Text(l10n.exportsGo),
          ),
        ),
      ],
      const SizedBox(height: 20),
      Text(l10n.jobProgress, style: theme.textTheme.large),
      const SizedBox(height: 8),
      if (state.events.isEmpty)
        Text(l10n.jobNoEvents, style: theme.textTheme.muted),
    ];

    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
        SliverList.list(children: header),
        // Built as they scroll into view: a long novel has many events.
        SliverList.builder(
          itemCount: state.events.length,
          itemBuilder: (context, index) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              eventText(l10n, state.events[index]),
              style: theme.textTheme.small,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  static String _liveText(AppLocalizations l10n, LiveState live) =>
      switch (live) {
        LiveState.connecting => l10n.liveConnecting,
        LiveState.live => l10n.liveNow,
        LiveState.reconnecting => l10n.liveReconnecting,
        LiveState.polling => l10n.livePolling,
        LiveState.ended => l10n.liveEnded,
      };
}

class _Gate extends StatelessWidget {
  const _Gate({
    required this.novelId,
    required this.gate,
    required this.sent,
    required this.canSteer,
    required this.busy,
    required this.onApprove,
    required this.onDecline,
  });

  final String novelId;
  final String? gate;
  final bool sent;
  final bool canSteer;
  final bool busy;
  final ValueChanged<String> onApprove;
  final ValueChanged<String> onDecline;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final gate = this.gate;
    if (gate == null) {
      return ShadAlert(description: Text(l10n.gateUnknownBody));
    }
    // Where the thing to approve can be looked at.
    final review = switch (gate) {
      'bible' => '/novels/$novelId/bible',
      'outline' => '/novels/$novelId/outline',
      'scene' || 'chapter' => '/novels/$novelId/read',
      _ => null,
    };
    return ShadCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.gateTitle(gateName(l10n, gate)),
            style: theme.textTheme.large,
          ),
          const SizedBox(height: 4),
          Text(switch (gate) {
            'bible' => l10n.gateBibleBody,
            'outline' => l10n.gateOutlineBody,
            'chapter' => l10n.gateChapterBody,
            _ => l10n.gateSceneBody,
          }, style: theme.textTheme.muted),
          const SizedBox(height: 12),
          if (sent)
            Text(l10n.gateSent, style: theme.textTheme.small)
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (review != null)
                  ShadButton.outline(
                    onPressed: () => context.go(review),
                    child: Text(l10n.gateReview),
                  ),
                // Writing together stops before a scene so it can be written.
                if (gate == 'scene' && canSteer)
                  ShadButton.outline(
                    onPressed: () => context.go('/novels/$novelId/write'),
                    child: Text(l10n.gateWrite),
                  ),
                if (canSteer) ...[
                  ShadButton(
                    onPressed: busy ? null : () => onApprove(gate),
                    child: Text(l10n.gateApprove),
                  ),
                  ShadButton.destructive(
                    onPressed: busy ? null : () => onDecline(gate),
                    child: Text(l10n.gateDecline),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _Budget extends StatefulWidget {
  const _Budget({
    required this.spent,
    required this.novelId,
    required this.canSteer,
    required this.busy,
    required this.onRaise,
  });

  final String spent;
  final String novelId;
  final bool canSteer;
  final bool busy;
  final ValueChanged<String> onRaise;

  @override
  State<_Budget> createState() => _BudgetState();
}

class _BudgetState extends State<_Budget> {
  final _limit = TextEditingController();

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final text = _limit.text.trim();
    final valid = isValidUsdLimit(text);
    return ShadCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.budgetPausedTitle, style: theme.textTheme.large),
          const SizedBox(height: 4),
          Text(
            l10n.budgetPausedBody(widget.spent),
            style: theme.textTheme.muted,
          ),
          if (widget.canSteer) ...[
            const SizedBox(height: 12),
            Text(l10n.budgetNewLimit, style: theme.textTheme.small),
            const SizedBox(height: 6),
            ShadInput(controller: _limit, onChanged: (_) => setState(() {})),
            if (text.isNotEmpty && !valid) ...[
              const SizedBox(height: 4),
              Text(
                l10n.moneyInvalid,
                style: theme.textTheme.small.copyWith(
                  color: theme.colorScheme.destructive,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ShadButton(
                  onPressed: valid && !widget.busy
                      ? () => widget.onRaise(text)
                      : null,
                  child: Text(l10n.budgetRaise),
                ),
                // The limit reached may be the novel's, which is set there.
                ShadButton.outline(
                  onPressed: () =>
                      context.go('/novels/${widget.novelId}/spend'),
                  child: Text(l10n.spendOpen),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
