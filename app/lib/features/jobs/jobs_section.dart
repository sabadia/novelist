import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/features/jobs/job_panel.dart';
import 'package:novelist_app/features/novels/novels_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';

/// The newest job of a novel, or null if none has run.
final latestJobProvider = FutureProvider.autoDispose.family<JobView?, String>((
  ref,
  novelId,
) async {
  final repo = ref.watch(novelsRepositoryProvider);
  if (repo == null) return null;
  final jobs = await repo.recentJobs(novelId, limit: 1);
  return jobs.isEmpty ? null : jobs.first;
});

/// The Jobs part of a novel: the job asked for, or else the newest one.
class JobsSection extends ConsumerWidget {
  const JobsSection({super.key, required this.novelId, this.jobId});

  final String novelId;
  final String? jobId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = jobId;
    if (chosen != null) {
      return JobPanel(key: ValueKey(chosen), novelId: novelId, jobId: chosen);
    }
    return AsyncView<JobView?>(
      value: ref.watch(latestJobProvider(novelId)),
      onRetry: () => ref.invalidate(latestJobProvider(novelId)),
      isEmpty: (job) => job == null,
      empty: EmptyState(message: context.l10n.jobNone),
      data: (context, job) =>
          JobPanel(key: ValueKey(job!.id), novelId: novelId, jobId: job.id),
    );
  }
}
