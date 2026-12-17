import 'package:flutter/widgets.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/l10n/generated/app_localizations.dart';

export 'package:novelist_app/l10n/generated/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// The message for an error, in the person's language. A server code with a
/// specific meaning wins over the general message for its kind.
String errorText(AppLocalizations l10n, AppError error) {
  switch (error.code) {
    case 'pair.invalid_code':
      return l10n.errPairInvalid;
    case 'auth.invalid_token':
      return l10n.errTokenInvalid;
    // A 409 says many different things; the code tells which.
    case 'novel.has_active_jobs':
      return l10n.errJobRunning;
    case 'outline.insert_unsupported':
      return l10n.addSceneNote;
    case 'manuscript.entity_in_use':
      return l10n.errEntityInUse;
    case 'branch.name_taken':
      return l10n.errBranchName;
    case 'repair.not_proposed':
      return l10n.errRepairNotProposed;
    case 'repair.stale_base':
      return l10n.errRepairStale;
    case 'canon.unknown_entity':
      return l10n.errCanonUnknownEntity;
    case 'canon.invalid_close':
    case 'canon.already_retracted':
    case 'canon.unknown_assertion':
      return l10n.errCanonClose;
    case 'job.not_started':
      return l10n.errJobNotStarted;
    case 'job.cannot_resume':
      return l10n.errJobCannotResume;
    case 'jobs.invalid_state':
      return l10n.errJobState;
    case 'idempotency.in_progress':
      return l10n.errStillStarting;
    case 'idempotency.key_reused':
      return l10n.errKeyReused;
    case 'settings.tier_unconfigured':
      return l10n.errTierUnconfigured;
    case 'llm.budget_exceeded':
      return l10n.errBudgetExceeded;
    case 'content.adult_disabled':
      return l10n.errAdultDisabled;
    case 'content.consent_required':
      return l10n.errConsentRequired;
    case 'novel.content_locked':
      return l10n.errContentLocked;
    case 'model.no_uncensored_route':
      return l10n.errNoUncensoredRoute;
    case 'config.invalid':
      return l10n.errConfigInvalid;
    case 'config.exists':
      return l10n.errConfigExists;
    case 'config.no_models_file':
      return l10n.errNoModelsFile;
    case 'provider.in_use':
      return l10n.errProviderInUse;
    case 'provider.name_taken':
      return l10n.errProviderName;
    case 'secret_store.not_configured':
      return l10n.errSecretStore;
  }
  return switch (error.kind) {
    AppErrorKind.unreachable => l10n.errUnreachable,
    AppErrorKind.timeout => l10n.errTimeout,
    AppErrorKind.certificate => l10n.errCertificate,
    AppErrorKind.mixedContent => l10n.errMixedContent,
    AppErrorKind.unauthenticated => l10n.errUnauthenticated,
    AppErrorKind.forbidden => l10n.errForbidden,
    AppErrorKind.notFound => l10n.errNotFound,
    AppErrorKind.conflict => l10n.errConflict,
    AppErrorKind.stale => l10n.errStale,
    AppErrorKind.gone => l10n.errGone,
    AppErrorKind.invalid => l10n.errInvalid,
    AppErrorKind.rateLimited =>
      error.retryAfter == null
          ? l10n.errRateLimitedNoWait
          : l10n.errRateLimited(error.retryAfter!.inSeconds),
    AppErrorKind.server => l10n.errServer,
    AppErrorKind.unknown => l10n.errUnknown,
  };
}

String roleText(AppLocalizations l10n, Role role) => switch (role) {
  Role.viewer => l10n.roleViewer,
  Role.editor => l10n.roleEditor,
  Role.owner => l10n.roleOwner,
};
