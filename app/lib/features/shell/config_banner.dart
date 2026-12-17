import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novelist_app/features/jobs/jobs_repository.dart';
import 'package:novelist_app/features/novels/novels_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// What would stop every job, shown to the owner on every page as one slim
/// line: no worker is running, or no model is configured. Anyone else cannot
/// fix either, so they see nothing here (a start form still says why it is
/// disabled). With both problems it names the worker, whose status page also
/// says the models are not set up; it stays one line so a phone keeps its room.
class ConfigBanner extends ConsumerWidget {
  const ConfigBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final noWorker = ref.watch(workerAliveProvider).value == false;
    final noModels =
        ref.watch(serverInfoProvider).value?.modelsConfigured == false;
    // The status calls only answer an owner, so a non-owner has no worker
    // answer and sees nothing.
    final isOwner = ref.watch(workerStatusProvider).value != null;
    if (!isOwner || (!noWorker && !noModels)) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.destructive.withValues(alpha: 0.08),
          border: Border.all(color: theme.colorScheme.destructive),
          borderRadius: theme.radius,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  noWorker ? l10n.bannerNoWorker : l10n.bannerNoModels,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.small,
                ),
              ),
              const SizedBox(width: 8),
              ShadButton.ghost(
                size: ShadButtonSize.sm,
                onPressed: () =>
                    context.go(noWorker ? '/admin/status' : '/admin/models'),
                child: Text(noWorker ? l10n.bannerStatus : l10n.bannerModels),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
