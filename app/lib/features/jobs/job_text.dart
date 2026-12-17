import 'package:novelist_app/core/sse/job_follower.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';

/// The words for what the server calls a job's kind.
String jobKindText(AppLocalizations l10n, JobKind kind) {
  if (kind == JobKind.setup) return l10n.kindSetup;
  if (kind == JobKind.generate) return l10n.kindGenerate;
  if (kind == JobKind.export_) return l10n.kindExport;
  if (kind == JobKind.repair) return l10n.kindRepair;
  return l10n.kindRevise;
}

/// The words for a status as the server writes it (`waiting_for_approval`).
String statusNameText(AppLocalizations l10n, String wire) => switch (wire) {
  'queued' => l10n.statusQueued,
  'running' => l10n.statusRunning,
  'waiting_for_approval' => l10n.statusWaiting,
  'paused_for_budget' => l10n.statusPaused,
  'succeeded' => l10n.statusSucceeded,
  'failed' => l10n.statusFailed,
  'cancelled' => l10n.statusCancelled,
  _ => wire,
};

String jobStatusText(AppLocalizations l10n, JobStatus status) =>
    statusNameText(l10n, switch (status) {
      JobStatus.waitingForApproval => 'waiting_for_approval',
      JobStatus.pausedForBudget => 'paused_for_budget',
      _ => status.name,
    });

/// What a failed job's `error_code` means. An unknown code is shown as it is.
String jobErrorText(AppLocalizations l10n, String code) => switch (code) {
  'llm.output_invalid' => l10n.jobErrOutput,
  'llm.request_failed' => l10n.jobErrRequest,
  'llm.model_unpriced' => l10n.jobErrUnpriced,
  'draft.rejected' => l10n.jobErrDraft,
  'models.tier_unconfigured' => l10n.jobErrTier,
  'model.no_uncensored_route' => l10n.errNoUncensoredRoute,
  'floor.minor' ||
  'floor.age_vague' ||
  'floor.age_missing' => l10n.jobErrFloorAge,
  'floor.classifier_unavailable' => l10n.jobErrFloorClassifier,
  'floor.violation' ||
  'floor.bestiality' ||
  'floor.real_person' => l10n.jobErrFloor,
  'embedding.request_failed' => l10n.jobErrEmbedding,
  'context.required_over_budget' => l10n.jobErrContext,
  'internal.error' => l10n.jobErrInternal,
  _ => l10n.jobStopped(code),
};

String gateName(AppLocalizations l10n, String gate) => switch (gate) {
  'bible' => l10n.gateBibleName,
  'outline' => l10n.gateOutlineName,
  'scene' => l10n.gateSceneName,
  'chapter' => l10n.gateChapterName,
  _ => gate,
};

/// One line of a job's progress. Events carry counts, never prose.
String eventText(AppLocalizations l10n, JobEvent event) {
  int n(String key) => switch (event.data[key]) {
    final num value => value.toInt(),
    _ => 0,
  };
  // The server counts scenes from one across the whole novel.
  final number = n('ordinal');
  switch (event.type) {
    case 'status':
      return l10n.eventStatus(statusNameText(l10n, '${event.data['to']}'));
    case 'setup.bible':
      return l10n.eventBible(n('characters'), n('facts'));
    case 'setup.outline':
      return l10n.eventOutline(n('chapters'), n('scenes'));
    case 'scene.committed' || 'scene.edited':
      final line = event.type == 'scene.committed'
          ? l10n.eventSceneCommitted(number, n('words'))
          : l10n.eventSceneEdited(number, n('words'));
      if (n('repairs') == 0 && n('unresolved') == 0) return line;
      return '$line (${l10n.eventSceneNotes(n('repairs'), n('unresolved'))})';
    case 'scene.revised':
      return l10n.eventSceneRevised(
        number,
        n('added'),
        n('retracted'),
        n('marked_stale'),
      );
    case 'repair.proposed':
      return l10n.eventRepair(number);
    case 'export.ready':
      return l10n.eventExport('${event.data['format']}');
    case 'paused_for_budget':
      return l10n.eventPaused;
    default:
      return event.type;
  }
}
