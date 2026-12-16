import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/jobs/job_history.dart';
import 'package:novelist_app/features/jobs/job_panel.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The Jobs part of a novel: the job asked for (else the newest one) and the
/// history of all of them, side by side when there is room.
class JobsSection extends ConsumerStatefulWidget {
  const JobsSection({super.key, required this.novelId, this.jobId});

  final String novelId;
  final String? jobId;

  @override
  ConsumerState<JobsSection> createState() => _JobsSectionState();
}

class _JobsSectionState extends ConsumerState<JobsSection> {
  /// On a narrow window, whether the list is shown instead of the job.
  bool _showList = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final novelId = widget.novelId;
    final session = ref.watch(sessionProvider).value;
    final canStart =
        session is SignedIn &&
        session.identity.can(Role.editor, novelId: novelId);
    final history = ref.watch(jobHistoryProvider(novelId));

    Widget panel(String id) =>
        JobPanel(key: ValueKey(id), novelId: novelId, jobId: id);

    void select(String id) {
      setState(() => _showList = false);
      context.go('/novels/$novelId/jobs?job=$id');
    }

    final body = AsyncView<JobHistory>(
      value: history,
      onRetry: () => ref.invalidate(jobHistoryProvider(novelId)),
      // A job asked for by id is shown even before the list knows of it.
      isEmpty: (h) => h.jobs.isEmpty && widget.jobId == null,
      empty: EmptyState(message: l10n.jobNone),
      data: (context, loaded) {
        final selected = widget.jobId ?? loaded.jobs.first.id;
        final list = JobHistoryList(
          novelId: novelId,
          history: loaded,
          selected: selected,
          onSelect: select,
        );
        return LayoutBuilder(
          builder: (context, box) {
            if (box.maxWidth >= 900) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(width: 280, child: list),
                  const SizedBox(width: 24),
                  Expanded(child: panel(selected)),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ShadButton.ghost(
                    size: ShadButtonSize.sm,
                    onPressed: () => setState(() => _showList = !_showList),
                    child: Text(
                      _showList ? l10n.jobsHistoryHide : l10n.jobsHistory,
                    ),
                  ),
                ),
                Expanded(child: _showList ? list : panel(selected)),
              ],
            );
          },
        );
      },
    );

    if (!canStart) return body;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: ShadButton.outline(
            size: ShadButtonSize.sm,
            onPressed: () => context.go('/novels/$novelId/generate'),
            child: Text(l10n.generateButton),
          ),
        ),
        Expanded(child: body),
      ],
    );
  }
}
