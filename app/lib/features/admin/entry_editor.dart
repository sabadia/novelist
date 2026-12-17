import 'package:flutter/widgets.dart';
import 'package:novelist_app/features/admin/models_draft.dart';
import 'package:novelist_app/features/jobs/start_widgets.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// A labelled text field that keeps what is typed and tells the draft at once.
class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.value,
    required this.onChanged,
    this.placeholder,
    this.problem,
    this.keyboardType,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final String? placeholder;
  final String? problem;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: theme.textTheme.small),
        const SizedBox(height: 4),
        ShadInput(
          initialValue: value,
          placeholder: placeholder == null ? null : Text(placeholder!),
          keyboardType: keyboardType,
          onChanged: onChanged,
        ),
        if (problem != null) ProblemLine(problem!),
      ],
    );
  }
}

/// The connection to call, chosen from the saved connections.
class ConnectionPicker extends StatelessWidget {
  const ConnectionPicker({
    super.key,
    required this.providers,
    required this.value,
    required this.onChanged,
    this.problem,
  });

  final List<ProviderView> providers;
  final String? value;
  final ValueChanged<String?> onChanged;
  final String? problem;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final names = {for (final p in providers) p.id: p.name};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.entryProvider, style: theme.textTheme.small),
        const SizedBox(height: 4),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ShadSelect<String>(
            minWidth: 220,
            placeholder: Text(l10n.entryProvider),
            initialValue: names.containsKey(value) ? value : null,
            onChanged: onChanged,
            selectedOptionBuilder: (context, id) => Text(names[id] ?? id),
            options: [
              for (final p in providers)
                ShadOption(value: p.id, child: Text(p.name)),
            ],
          ),
        ),
        if (problem != null) ProblemLine(problem!),
      ],
    );
  }
}

String? _problemText(AppLocalizations l10n, EntryProblem p) => switch (p) {
  EntryProblem.connection => l10n.errPickConnection,
  EntryProblem.modelName => l10n.errModelName,
  EntryProblem.priceRef => l10n.errPriceRef,
  EntryProblem.rate => l10n.errRate,
  EntryProblem.bothRates => l10n.errBothRates,
  EntryProblem.batch => l10n.errBatch,
  EntryProblem.dimension => l10n.errDimension,
};

/// One model of a chain: which connection, which model, how it is priced and
/// what it may do. [showProblems] turns on the inline errors once a person has
/// tried to check or save.
class EntryEditor extends StatefulWidget {
  const EntryEditor({
    super.key,
    required this.entry,
    required this.providers,
    required this.showProblems,
    required this.onChanged,
    this.lockUncensored = false,
    this.showUncensored = true,
  });

  final EntryDraft entry;
  final List<ProviderView> providers;
  final bool showProblems;
  final VoidCallback onChanged;

  /// The classifier must always be allowed to read explicit text.
  final bool lockUncensored;

  /// Whether to offer the explicit-fiction statement at all.
  final bool showUncensored;

  @override
  State<EntryEditor> createState() => _EntryEditorState();
}

class _EntryEditorState extends State<EntryEditor> {
  bool _more = false;

  void _change(void Function() edit) {
    setState(edit);
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final e = widget.entry;
    final problems = widget.showProblems ? e.problems() : <EntryProblem>{};
    String? say(EntryProblem p) =>
        problems.contains(p) ? _problemText(l10n, p) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConnectionPicker(
          providers: widget.providers,
          value: e.providerId,
          problem: say(EntryProblem.connection),
          onChanged: (v) => _change(() => e.providerId = v),
        ),
        const SizedBox(height: 8),
        _Field(
          label: l10n.entryModel,
          value: e.model,
          problem: say(EntryProblem.modelName),
          onChanged: (v) => _change(() => e.model = v.trim()),
        ),
        const SizedBox(height: 8),
        _Field(
          label: l10n.entryPriceRef,
          placeholder: l10n.entryPriceRefHint,
          value: e.priceRef,
          problem: say(EntryProblem.priceRef),
          onChanged: (v) => _change(() => e.priceRef = v),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            SizedBox(
              width: 220,
              child: _Field(
                label: l10n.entryRateIn,
                value: e.rateIn,
                keyboardType: TextInputType.number,
                problem: say(EntryProblem.rate),
                onChanged: (v) => _change(() => e.rateIn = v),
              ),
            ),
            SizedBox(
              width: 220,
              child: _Field(
                label: l10n.entryRateOut,
                value: e.rateOut,
                keyboardType: TextInputType.number,
                onChanged: (v) => _change(() => e.rateOut = v),
              ),
            ),
          ],
        ),
        if (say(EntryProblem.bothRates) != null)
          ProblemLine(say(EntryProblem.bothRates)!),
        const SizedBox(height: 4),
        Text(l10n.entryPriceNote, style: theme.textTheme.muted),
        const SizedBox(height: 8),
        if (widget.showUncensored)
          ShadSwitch(
            value: widget.lockUncensored || e.uncensored,
            onChanged: widget.lockUncensored
                ? null
                : (v) => _change(() => e.uncensored = v),
            label: Text(l10n.entryUncensored),
          ),
        const SizedBox(height: 8),
        ShadSwitch(
          value: e.prompted,
          onChanged: (v) => _change(() => e.prompted = v),
          label: Text(l10n.entryPrompted),
        ),
        const SizedBox(height: 4),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ShadButton.ghost(
            size: ShadButtonSize.sm,
            onPressed: () => setState(() => _more = !_more),
            child: Text(l10n.entryAdvanced),
          ),
        ),
        if (_more) ...[
          _Field(
            label: l10n.entryBatch,
            value: e.batch,
            keyboardType: TextInputType.number,
            problem: say(EntryProblem.batch),
            onChanged: (v) => _change(() => e.batch = v),
          ),
          const SizedBox(height: 8),
          Text(l10n.entryReasoning, style: theme.textTheme.small),
          const SizedBox(height: 4),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ShadSelect<String>(
              key: const ValueKey('reasoning'),
              minWidth: 240,
              initialValue: switch (e.reasoning) {
                null => 'unknown',
                true => 'yes',
                false => 'no',
              },
              onChanged: (v) => _change(
                () => e.reasoning = switch (v) {
                  'yes' => true,
                  'no' => false,
                  _ => null,
                },
              ),
              selectedOptionBuilder: (context, v) => Text(switch (v) {
                'yes' => l10n.reasonYes,
                'no' => l10n.reasonNo,
                _ => l10n.reasonUnknown,
              }),
              options: [
                ShadOption(value: 'unknown', child: Text(l10n.reasonUnknown)),
                ShadOption(value: 'yes', child: Text(l10n.reasonYes)),
                ShadOption(value: 'no', child: Text(l10n.reasonNo)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// The embedding model: a connection, a model name, its width.
class EmbeddingEditor extends StatelessWidget {
  const EmbeddingEditor({
    super.key,
    required this.entry,
    required this.providers,
    required this.showProblems,
    required this.onChanged,
    required this.showUncensored,
  });

  final EmbeddingDraft entry;
  final List<ProviderView> providers;
  final bool showProblems;
  final VoidCallback onChanged;
  final bool showUncensored;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final problems = showProblems ? entry.problems() : <EntryProblem>{};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConnectionPicker(
          providers: providers,
          value: entry.providerId,
          problem: problems.contains(EntryProblem.connection)
              ? l10n.errPickConnection
              : null,
          onChanged: (v) {
            entry.providerId = v;
            onChanged();
          },
        ),
        const SizedBox(height: 8),
        _Field(
          label: l10n.entryModel,
          value: entry.model,
          problem: problems.contains(EntryProblem.modelName)
              ? l10n.errModelName
              : null,
          onChanged: (v) {
            entry.model = v.trim();
            onChanged();
          },
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 220,
          child: _Field(
            label: l10n.embeddingWidth,
            value: entry.dimension,
            keyboardType: TextInputType.number,
            problem: problems.contains(EntryProblem.dimension)
                ? l10n.errDimension
                : null,
            onChanged: (v) {
              entry.dimension = v;
              onChanged();
            },
          ),
        ),
        if (showUncensored) ...[
          const SizedBox(height: 8),
          _SwitchRow(
            value: entry.uncensored,
            label: l10n.embeddingUncensored,
            onChanged: (v) {
              entry.uncensored = v;
              onChanged();
            },
          ),
        ],
      ],
    );
  }
}

class _SwitchRow extends StatefulWidget {
  const _SwitchRow({
    required this.value,
    required this.label,
    required this.onChanged,
  });

  final bool value;
  final String label;
  final ValueChanged<bool> onChanged;

  @override
  State<_SwitchRow> createState() => _SwitchRowState();
}

class _SwitchRowState extends State<_SwitchRow> {
  late bool _value = widget.value;

  @override
  Widget build(BuildContext context) => ShadSwitch(
    value: _value,
    onChanged: (v) {
      setState(() => _value = v);
      widget.onChanged(v);
    },
    label: Text(widget.label),
  );
}
