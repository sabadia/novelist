import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';

String assertionKindText(AppLocalizations l10n, AssertionKind kind) {
  if (kind == AssertionKind.belief) return l10n.kindBelief;
  if (kind == AssertionKind.plan) return l10n.kindPlan;
  if (kind == AssertionKind.rule) return l10n.kindRule;
  if (kind == AssertionKind.foreshadow) return l10n.kindForeshadow;
  return l10n.kindFact;
}

String assertionStatusText(AppLocalizations l10n, AssertionStatus status) {
  if (status == AssertionStatus.stale) return l10n.statusStale;
  if (status == AssertionStatus.retracted) return l10n.statusRetracted;
  return l10n.statusActive;
}

String originText(AppLocalizations l10n, Origin origin) =>
    origin == Origin.extracted ? l10n.originExtracted : l10n.originAuthor;

/// `located_at` read as words: `located at`.
String predicateText(String predicate) => predicate.replaceAll('_', ' ');

/// Who or what a fact is about, then what is said, then of whom or what.
String sentenceOf(AssertionView fact) => [
  fact.subjectName ?? fact.subject,
  predicateText(fact.predicate),
  fact.objectName ?? fact.objectValue ?? fact.objectEntity ?? '',
].where((part) => part.isNotEmpty).join(' ');

/// From which scene to which a fact holds.
String holdsText(AppLocalizations l10n, AssertionView fact) {
  final from = fact.validFrom == 0
      ? l10n.canonFrom
      : l10n.canonFromScene(fact.validFrom);
  final to = fact.validTo;
  return to == null ? from : '$from, ${l10n.canonUntil(to)}';
}
