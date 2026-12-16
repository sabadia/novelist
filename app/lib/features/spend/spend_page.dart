import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/core/format.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/jobs/start_widgets.dart';
import 'package:novelist_app/features/novels/novel_overview.dart';
import 'package:novelist_app/features/novels/novels_repository.dart';
import 'package:novelist_app/features/spend/spend_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

String roleName(AppLocalizations l10n, String wire) => switch (wire) {
  'architect' => l10n.roleArchitect,
  'outliner' => l10n.roleOutliner,
  'planner' => l10n.rolePlanner,
  'novelist' => l10n.roleNovelist,
  'extractor' => l10n.roleExtractor,
  'validator' => l10n.roleValidator,
  'impact_checker' => l10n.roleImpact,
  'summarizer' => l10n.roleSummarizer,
  'editor' => l10n.roleLineEditor,
  _ => wire,
};

String tierName(AppLocalizations l10n, String wire) => switch (wire) {
  'premium' => l10n.tierPremium,
  'standard' => l10n.tierStandard,
  'economy' => l10n.tierEconomy,
  'local' => l10n.tierLocal,
  _ => wire,
};

/// What the novel has spent, by role, and the cap and model tiers that steer
/// it. Editors see it; owners of the novel change it.
class SpendPage extends ConsumerWidget {
  const SpendPage({super.key, required this.novelId});

  final String novelId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final session = ref.watch(sessionProvider).value;
    final identity = session is SignedIn ? session.identity : null;
    if (identity == null || !identity.can(Role.editor, novelId: novelId)) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(l10n.editorsOnly, style: theme.textTheme.muted),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.spendTitle, style: theme.textTheme.h4),
          const SizedBox(height: 12),
          AsyncView<UsageView>(
            value: ref.watch(novelUsageProvider(novelId)),
            onRetry: () => ref.invalidate(novelUsageProvider(novelId)),
            skeleton: const SkeletonList(rows: 3, compact: true),
            isEmpty: (_) => false,
            data: (context, usage) => _Usage(usage: usage),
          ),
          const SizedBox(height: 28),
          Text(l10n.novelSettingsTitle, style: theme.textTheme.h4),
          const SizedBox(height: 12),
          AsyncView<SettingsView>(
            value: ref.watch(novelSettingsProvider(novelId)),
            onRetry: () => ref.invalidate(novelSettingsProvider(novelId)),
            skeleton: const SkeletonList(rows: 3, compact: true),
            isEmpty: (_) => false,
            data: (context, settings) => _SettingsForm(
              // A new version starts the form again from what the server has.
              key: ValueKey('settings-${settings.version}'),
              novelId: novelId,
              settings: settings,
              canEdit: identity.can(Role.owner, novelId: novelId),
            ),
          ),
        ],
      ),
    );
  }
}

class _Usage extends StatelessWidget {
  const _Usage({required this.usage});

  final UsageView usage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final total = double.tryParse(usage.totalUsd) ?? 0;
    final cap = double.tryParse(usage.budgetUsd ?? '');

    Widget tile(String label, String value) => SizedBox(
      width: 200,
      child: ShadCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.muted),
            const SizedBox(height: 4),
            Text(value, style: theme.textTheme.large),
          ],
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            tile(l10n.spendTotal, formatUsd(usage.totalUsd)),
            tile(
              l10n.spendCap,
              usage.budgetUsd == null
                  ? l10n.statNoBudget
                  : formatUsd(usage.budgetUsd!),
            ),
            if (usage.remainingUsd != null)
              tile(l10n.spendRemaining, formatUsd(usage.remainingUsd!)),
            tile(l10n.spendSettled, formatUsd(usage.settledUsd)),
            tile(l10n.spendInFlight, formatUsd(usage.inFlightUsd)),
            tile(l10n.spendUnresolved, formatUsd(usage.unresolvedUsd)),
            if (usage.usdPerThousandWords != null)
              tile(
                l10n.spendPerThousand,
                formatUsd(usage.usdPerThousandWords!),
              ),
          ],
        ),
        if (cap != null && cap > 0) ...[
          const SizedBox(height: 12),
          ShadProgress(value: (total / cap).clamp(0, 1).toDouble()),
        ],
        const SizedBox(height: 20),
        Text(l10n.spendByRole, style: theme.textTheme.large),
        const SizedBox(height: 8),
        if (usage.roles.isEmpty)
          Text(l10n.spendNone, style: theme.textTheme.muted),
        for (final role in usage.roles)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        roleName(l10n, role.role),
                        style: theme.textTheme.small,
                      ),
                    ),
                    Text(
                      formatUsd(role.settledUsd),
                      style: theme.textTheme.small,
                    ),
                  ],
                ),
                Text(
                  l10n.spendRoleLine(
                    role.calls,
                    formatCount(role.inputTokens, locale),
                    formatCount(role.outputTokens, locale),
                  ),
                  style: theme.textTheme.muted,
                ),
                const SizedBox(height: 4),
                // The role's share of everything counted so far.
                ShadProgress(
                  value: total == 0
                      ? 0
                      : ((double.tryParse(role.settledUsd) ?? 0) / total)
                            .clamp(0, 1)
                            .toDouble(),
                  minHeight: 4,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

const _default = 'default';

class _SettingsForm extends ConsumerStatefulWidget {
  const _SettingsForm({
    super.key,
    required this.novelId,
    required this.settings,
    required this.canEdit,
  });

  final String novelId;
  final SettingsView settings;
  final bool canEdit;

  @override
  ConsumerState<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends ConsumerState<_SettingsForm> {
  late final _cap = TextEditingController(
    text: _trimmed(widget.settings.usdBudget),
  );
  late final Map<String, String> _chosen = {
    for (final entry
        in widget.settings.roleTiers?.entries ??
            const <MapEntry<String, Tier>>[])
      entry.key: entry.value.name,
  };
  bool _busy = false;
  AppError? _error;

  /// `5.000000` is shown as `5`, so an untouched cap reads as it was typed.
  static String _trimmed(String? amount) {
    if (amount == null) return '';
    if (!amount.contains('.')) return amount;
    return amount
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  @override
  void dispose() {
    _cap.dispose();
    super.dispose();
  }

  bool get _capOk => _cap.text.trim().isEmpty || isValidNovelCap(_cap.text);

  Future<void> _save() async {
    if (!_capOk) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final cap = _cap.text.trim();
    try {
      await ref
          .read(spendRepositoryProvider)!
          .save(
            widget.novelId,
            version: widget.settings.version,
            usdBudget: cap.isEmpty ? null : cap,
            roleTiers: _chosen,
          );
      _reload();
    } on AppError catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The settings share the novel's version, so everything that shows either
  /// is read again.
  void _reload() {
    ref.invalidate(novelSettingsProvider(widget.novelId));
    ref.invalidate(novelUsageProvider(widget.novelId));
    ref.invalidate(novelStatsProvider(widget.novelId));
    ref.invalidate(novelProvider(widget.novelId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final settings = widget.settings;
    final configured = settings.configuredTiers?.map((t) => t.name).toSet();
    final models = ref.watch(tierModelsProvider).value;
    final usage = ref.watch(novelUsageProvider(widget.novelId)).value;

    bool missing(String tier) =>
        configured != null && !configured.contains(tier);
    String label(String tier) => missing(tier)
        ? l10n.tierMissing(tierName(l10n, tier))
        : tierName(l10n, tier);

    final broken = [
      for (final entry in settings.defaults.entries)
        if (missing(_chosen[entry.key] ?? entry.value.name))
          roleName(l10n, entry.key),
    ];

    final spent = double.tryParse(usage?.totalUsd ?? '') ?? 0;
    final cap = _capOk ? double.tryParse(_cap.text.trim()) : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.canEdit) ...[
          ShadAlert(description: Text(l10n.settingsOwnerOnly)),
          const SizedBox(height: 12),
        ],
        Text(l10n.capLabel, style: theme.textTheme.small),
        const SizedBox(height: 6),
        ShadInput(
          controller: _cap,
          readOnly: !widget.canEdit,
          onChanged: (_) => setState(() {}),
        ),
        if (!_capOk) ProblemLine(l10n.capInvalid),
        if (cap != null && cap <= spent && spent > 0)
          ProblemLine(l10n.capBelowSpent(formatUsd(usage!.totalUsd))),
        const SizedBox(height: 20),
        Text(l10n.tiersTitle, style: theme.textTheme.large),
        if (broken.isNotEmpty) ...[
          const SizedBox(height: 8),
          ShadAlert.destructive(
            description: Text(l10n.tiersUnconfigured(broken.join(', '))),
          ),
        ],
        const SizedBox(height: 8),
        for (final entry in settings.defaults.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 180,
                  child: Text(
                    roleName(l10n, entry.key),
                    style: theme.textTheme.small,
                  ),
                ),
                ShadSelect<String>(
                  key: ValueKey('tier-${entry.key}'),
                  enabled: widget.canEdit,
                  minWidth: 240,
                  initialValue: _chosen[entry.key] ?? _default,
                  onChanged: (value) => setState(() {
                    if (value == null || value == _default) {
                      _chosen.remove(entry.key);
                    } else {
                      _chosen[entry.key] = value;
                    }
                  }),
                  selectedOptionBuilder: (context, value) => Text(
                    value == _default
                        ? l10n.tierDefault(tierName(l10n, entry.value.name))
                        : label(value),
                  ),
                  options: [
                    ShadOption(
                      value: _default,
                      child: Text(
                        l10n.tierDefault(tierName(l10n, entry.value.name)),
                      ),
                    ),
                    for (final tier in Tier.values)
                      ShadOption(
                        value: tier.name,
                        child: Text(label(tier.name)),
                      ),
                  ],
                ),
              ],
            ),
          ),
        if (models != null && models.tiers.isNotEmpty) ...[
          const SizedBox(height: 4),
          for (final tier in models.tiers)
            Text(
              l10n.tierModels(
                tierName(l10n, tier.tier.name),
                tier.models.join(', '),
              ),
              style: theme.textTheme.muted,
            ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 12),
          ShadAlert.destructive(
            description: Text(
              _error!.kind == AppErrorKind.stale
                  ? l10n.changedElsewhere
                  : errorText(l10n, _error!),
            ),
          ),
          if (_error!.kind == AppErrorKind.stale) ...[
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ShadButton.outline(
                size: ShadButtonSize.sm,
                onPressed: _reload,
                child: Text(l10n.retry),
              ),
            ),
          ],
        ],
        if (widget.canEdit) ...[
          const SizedBox(height: 16),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ShadButton(
              onPressed: _busy || !_capOk ? null : _save,
              child: Text(_busy ? l10n.saving : l10n.saveChanges),
            ),
          ),
        ],
      ],
    );
  }
}
