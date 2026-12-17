import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/format.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/features/admin/providers_repository.dart';
import 'package:novelist_app/features/jobs/jobs_repository.dart';
import 'package:novelist_app/features/novels/novels_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Whether the worker that runs jobs is there, how many jobs wait, and whether
/// any model is set up.
class StatusPage extends ConsumerWidget {
  const StatusPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final info = ref.watch(serverInfoProvider).value;
    final store = ref.watch(secretStoreProvider).value;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.statusHint, style: theme.textTheme.muted),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ShadButton.outline(
              onPressed: () {
                ref.invalidate(workerStatusProvider);
                ref.invalidate(serverInfoProvider);
                ref.invalidate(secretStoreProvider);
              },
              child: Text(l10n.statusRefresh),
            ),
          ),
          const SizedBox(height: 16),
          ShadCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.statusWorkers, style: theme.textTheme.large),
                const SizedBox(height: 8),
                AsyncView<WorkerStatus?>(
                  value: ref.watch(workerStatusProvider),
                  onRetry: () => ref.invalidate(workerStatusProvider),
                  skeleton: const SkeletonList(rows: 1, compact: true),
                  data: (context, status) {
                    if (status == null) {
                      return Text(
                        l10n.statusModelsUnknown,
                        style: theme.textTheme.muted,
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!status.alive)
                          ShadAlert(
                            description: Text(
                              l10n.statusNoWorkers(status.aliveWithinSeconds),
                            ),
                          ),
                        for (final w in status.workers)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              l10n.statusWorkerLine(
                                w.id,
                                w.version,
                                formatDateTime(w.beatAt, locale),
                              ),
                              style: theme.textTheme.small,
                            ),
                          ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.statusQueue(
                            status.queuedJobs,
                            status.runningJobs,
                          ),
                          style: theme.textTheme.muted,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ShadCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.statusModels, style: theme.textTheme.large),
                const SizedBox(height: 8),
                Text(switch (info?.modelsConfigured) {
                  true => l10n.statusModelsOk,
                  false => l10n.statusModelsNone,
                  null => l10n.statusModelsUnknown,
                }, style: theme.textTheme.small),
                if (info != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    l10n.statusConfigVersion(info.configVersion),
                    style: theme.textTheme.muted,
                  ),
                ],
                if (store != null && !store.configured) ...[
                  const SizedBox(height: 8),
                  ShadAlert(description: Text(l10n.secretStoreOff)),
                ] else if (store != null && store.unreadableKeys > 0) ...[
                  const SizedBox(height: 8),
                  ShadAlert.destructive(
                    description: Text(
                      l10n.secretStoreUnreadable(store.unreadableKeys),
                    ),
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
