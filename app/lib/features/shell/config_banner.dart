import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novelist_app/features/jobs/jobs_repository.dart';
import 'package:novelist_app/features/novels/novels_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// What would stop every job, shown to the owner on every page: no worker is
/// running, or no model is configured. Anyone else cannot fix either, so
/// they see nothing here (a start dialog still says why it is disabled).
class ConfigBanner extends ConsumerWidget {
  const ConfigBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final noWorker = ref.watch(workerAliveProvider).value == false;
    final noModels =
        ref.watch(serverInfoProvider).value?.modelsConfigured == false;
    // The status calls only answer an owner, so a non-owner has no worker
    // answer and sees the models line only when the server says so.
    final isOwner = ref.watch(workerStatusProvider).value != null;
    if (!isOwner || (!noWorker && !noModels)) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: ShadAlert.destructive(
        description: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (noWorker) Text(l10n.bannerNoWorker),
            if (noModels) Text(l10n.bannerNoModels),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (noWorker)
                  ShadButton.outline(
                    size: ShadButtonSize.sm,
                    onPressed: () => context.go('/admin/status'),
                    child: Text(l10n.bannerStatus),
                  ),
                if (noModels)
                  ShadButton.outline(
                    size: ShadButtonSize.sm,
                    onPressed: () => context.go('/admin/models'),
                    child: Text(l10n.bannerModels),
                  ),
                ShadButton.ghost(
                  size: ShadButtonSize.sm,
                  onPressed: () {
                    ref.invalidate(workerStatusProvider);
                    ref.invalidate(serverInfoProvider);
                  },
                  child: Text(l10n.bannerCheck),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
