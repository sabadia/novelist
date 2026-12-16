import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/format.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/features/novels/novels_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The numbers on a novel's dashboard.
class NovelStats {
  const NovelStats({
    required this.chapters,
    required this.scenes,
    required this.written,
    required this.stale,
    required this.words,
    required this.spent,
    required this.budgetLeft,
    required this.activeJob,
  });

  factory NovelStats.from(
    Outline outline,
    UsageView usage,
    List<JobView> jobs,
  ) {
    var scenes = 0;
    var written = 0;
    var stale = 0;
    for (final chapter in outline.chapters) {
      for (final scene in chapter.scenes) {
        scenes++;
        if (scene.revisionId != null) written++;
        if (scene.stale == true) stale++;
      }
    }
    final active = jobs.where((job) => _active.contains(job.status));
    return NovelStats(
      chapters: outline.chapters.length,
      scenes: scenes,
      written: written,
      stale: stale,
      words: usage.words ?? 0,
      spent: usage.totalUsd,
      budgetLeft: usage.remainingUsd,
      activeJob: active.isEmpty ? null : active.first,
    );
  }

  final int chapters;
  final int scenes;
  final int written;
  final int stale;
  final int words;

  /// USD, as the server wrote it.
  final String spent;

  /// USD left under the novel's cap, or null when there is no cap.
  final String? budgetLeft;

  /// A job that is working, waiting for a person, or paused for money.
  final JobView? activeJob;

  double get progress => scenes == 0 ? 0 : written / scenes;
}

final _active = {
  JobStatus.queued,
  JobStatus.running,
  JobStatus.waitingForApproval,
  JobStatus.pausedForBudget,
};

final novelStatsProvider = FutureProvider.family<NovelStats, String>((
  ref,
  id,
) async {
  final repo = ref.watch(novelsRepositoryProvider);
  if (repo == null) throw StateError('not signed in');
  final results = await Future.wait<Object>([
    repo.outline(id),
    repo.usage(id),
    repo.recentJobs(id),
  ]);
  return NovelStats.from(
    results[0] as Outline,
    results[1] as UsageView,
    results[2] as List<JobView>,
  );
});

/// The dashboard: progress, counts, spend and whether a job is working.
class NovelOverview extends ConsumerWidget {
  const NovelOverview({super.key, required this.novelId});

  final String novelId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncView<NovelStats>(
      value: ref.watch(novelStatsProvider(novelId)),
      onRetry: () => ref.invalidate(novelStatsProvider(novelId)),
      isEmpty: (_) => false,
      data: (context, stats) => _Stats(stats: stats),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.stats});

  final NovelStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final job = stats.activeJob;
    Widget tile(String label, String value) => SizedBox(
      width: 160,
      child: ShadCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.muted),
            const SizedBox(height: 6),
            Text(value, style: theme.textTheme.h3),
          ],
        ),
      ),
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (job != null) ...[
            ShadAlert(
              description: Text(
                job.status == JobStatus.pausedForBudget ||
                        job.status == JobStatus.waitingForApproval
                    ? l10n.jobPaused(job.status.name)
                    : l10n.runningJob(job.kind.name),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Text(
            l10n.progressLabel(stats.written, stats.scenes),
            style: theme.textTheme.small,
          ),
          const SizedBox(height: 8),
          ShadProgress(value: stats.progress),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              tile(l10n.statChapters, formatCount(stats.chapters, locale)),
              tile(l10n.statScenes, formatCount(stats.scenes, locale)),
              tile(l10n.statWritten, formatCount(stats.written, locale)),
              tile(l10n.statWords, formatCount(stats.words, locale)),
              tile(l10n.statStale, formatCount(stats.stale, locale)),
              tile(l10n.statSpent, formatUsd(stats.spent)),
              tile(
                l10n.statBudget,
                stats.budgetLeft == null
                    ? l10n.statNoBudget
                    : formatUsd(stats.budgetLeft!),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
