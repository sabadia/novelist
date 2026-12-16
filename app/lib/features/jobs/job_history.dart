import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/jobs/job_text.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The jobs of a novel read so far, newest first.
class JobHistory {
  const JobHistory({
    required this.jobs,
    this.nextCursor,
    this.loadingMore = false,
    this.moreError,
  });

  final List<JobView> jobs;

  /// Where the next page starts; null when there is no more.
  final String? nextCursor;
  final bool loadingMore;
  final AppError? moreError;
}

const _pageSize = 30;

class JobHistoryController extends AsyncNotifier<JobHistory> {
  JobHistoryController(this.novelId);

  final String novelId;

  Future<PageJobView> _page(String? cursor) async {
    final api = ref.read(apiProvider)!;
    final response = await guard(
      () => api.client.getJobsApi().jobsListJobs(
        novelId: novelId,
        cursor: cursor,
        limit: _pageSize,
      ),
    );
    return response.data!;
  }

  @override
  Future<JobHistory> build() async {
    if (ref.watch(apiProvider) == null) throw StateError('not signed in');
    final page = await _page(null);
    return JobHistory(jobs: page.items.toList(), nextCursor: page.nextCursor);
  }

  Future<void> loadMore() async {
    final now = state.value;
    if (now == null || now.nextCursor == null || now.loadingMore) return;
    state = AsyncData(
      JobHistory(jobs: now.jobs, nextCursor: now.nextCursor, loadingMore: true),
    );
    try {
      final page = await _page(now.nextCursor);
      if (!ref.mounted) return;
      state = AsyncData(
        JobHistory(
          jobs: [...now.jobs, ...page.items],
          nextCursor: page.nextCursor,
        ),
      );
    } on AppError catch (error) {
      if (!ref.mounted) return;
      state = AsyncData(
        JobHistory(
          jobs: now.jobs,
          nextCursor: now.nextCursor,
          moreError: error,
        ),
      );
    }
  }
}

final jobHistoryProvider = AsyncNotifierProvider.autoDispose
    .family<JobHistoryController, JobHistory, String>(JobHistoryController.new);

/// The list of jobs: what each was, how it ended and when it started.
class JobHistoryList extends ConsumerWidget {
  const JobHistoryList({
    super.key,
    required this.novelId,
    required this.history,
    required this.selected,
    required this.onSelect,
  });

  final String novelId;
  final JobHistory history;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final more = history.nextCursor != null;
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: history.jobs.length + (more ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == history.jobs.length) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (history.moreError != null)
                Text(
                  errorText(l10n, history.moreError!),
                  style: theme.textTheme.muted,
                ),
              ShadButton.ghost(
                onPressed: history.loadingMore
                    ? null
                    : () => ref
                          .read(jobHistoryProvider(novelId).notifier)
                          .loadMore(),
                child: Text(l10n.loadMore),
              ),
            ],
          );
        }
        final job = history.jobs[index];
        final created = job.createdAt;
        final current = job.id == selected;
        return Semantics(
          button: true,
          selected: current,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelect(job.id),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: current ? theme.colorScheme.secondary : null,
                border: Border.all(color: theme.colorScheme.border),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        jobKindText(l10n, job.kind),
                        style: theme.textTheme.small,
                      ),
                      job.status == JobStatus.failed
                          ? ShadBadge.destructive(
                              child: Text(jobStatusText(l10n, job.status)),
                            )
                          : ShadBadge.outline(
                              child: Text(jobStatusText(l10n, job.status)),
                            ),
                    ],
                  ),
                  if (created != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      l10n.jobsStartedAt(
                        DateFormat.yMMMd(locale)
                            .add_Hm()
                            .format(created.toLocal()),
                      ),
                      style: theme.textTheme.muted,
                    ),
                  ],
                  if (job.status == JobStatus.failed &&
                      job.errorCode != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      jobErrorText(l10n, job.errorCode!),
                      style: theme.textTheme.muted,
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
