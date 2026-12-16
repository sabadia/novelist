import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/design/typography.dart';
import 'package:novelist_app/features/bible/bible_repository.dart';
import 'package:novelist_app/features/canon/canon_repository.dart';
import 'package:novelist_app/features/canon/canon_text.dart';
import 'package:novelist_app/features/jobs/start_widgets.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Shows a fact with the words it was read from.
Future<void> showFactDialog(
  BuildContext context, {
  required String novelId,
  required String assertionId,
}) => showShadDialog<void>(
  context: context,
  builder: (_) => _FactDialog(novelId: novelId, assertionId: assertionId),
);

Future<void> showStateFactDialog(
  BuildContext context, {
  required String novelId,
}) => showShadDialog<void>(
  context: context,
  builder: (_) => _StateFactDialog(novelId: novelId),
);

Future<void> showCloseFactDialog(
  BuildContext context, {
  required String novelId,
  required AssertionView fact,
}) => showShadDialog<void>(
  context: context,
  builder: (_) => _CloseDialog(novelId: novelId, fact: fact),
);

Future<void> showRetractDialog(
  BuildContext context, {
  required String novelId,
  required AssertionView fact,
}) => showShadDialog<void>(
  context: context,
  builder: (_) => _RetractDialog(novelId: novelId, fact: fact),
);

class _FactDialog extends ConsumerWidget {
  const _FactDialog({required this.novelId, required this.assertionId});

  final String novelId;
  final String assertionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final key = (novelId: novelId, id: assertionId);
    return ShadDialog(
      title: Text(l10n.canonDetails),
      constraints: const BoxConstraints(maxWidth: 600),
      scrollable: true,
      actions: [
        ShadButton.ghost(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ],
      child: AsyncView<AssertionView>(
        value: ref.watch(assertionProvider(key)),
        onRetry: () => ref.invalidate(assertionProvider(key)),
        skeleton: const SkeletonList(rows: 2, compact: true),
        isEmpty: (_) => false,
        data: (context, fact) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(sentenceOf(fact), style: theme.textTheme.large),
            const SizedBox(height: 4),
            Text(holdsText(l10n, fact), style: theme.textTheme.muted),
            const SizedBox(height: 16),
            Text(l10n.canonEvidence, style: theme.textTheme.small),
            const SizedBox(height: 8),
            if (fact.evidence.isEmpty)
              Text(l10n.canonNoEvidence, style: theme.textTheme.muted),
            for (final span in fact.evidence)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (span.quote == null)
                      Text(l10n.canonEvidenceGone, style: theme.textTheme.muted)
                    else ...[
                      Text(
                        '“${span.quote}”',
                        style: proseStyle(
                          fontSize: 16,
                          color: theme.colorScheme.foreground,
                        ),
                      ),
                      if (span.sceneId != null)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: ShadButton.link(
                            padding: EdgeInsets.zero,
                            onPressed: () {
                              final router = GoRouter.of(context);
                              Navigator.of(context).pop();
                              router.go(
                                '/novels/$novelId/read?scene=${span.sceneId}',
                              );
                            },
                            child: Text(
                              l10n.canonEvidenceScene(span.sceneOrdinal ?? 0),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Reads canon again after a change to it.
void _refresh(WidgetRef ref) {
  ref.invalidate(canonSearchProvider);
  ref.invalidate(assertionProvider);
}

const _none = '';

class _StateFactDialog extends ConsumerStatefulWidget {
  const _StateFactDialog({required this.novelId});

  final String novelId;

  @override
  ConsumerState<_StateFactDialog> createState() => _StateFactDialogState();
}

final _predicate = RegExp(r'^[a-z][a-z0-9_]{0,59}$');

class _StateFactDialogState extends ConsumerState<_StateFactDialog> {
  final _said = TextEditingController();
  final _value = TextEditingController();
  final _from = TextEditingController();
  final _until = TextEditingController();
  String _subject = _none;
  String _object = _none;
  bool _pointsToEntry = false;
  String _kind = AssertionKind.fact.name;
  bool _everyone = true;
  final Set<String> _knownTo = {};
  bool _busy = false;
  bool _tried = false;
  AppError? _error;

  @override
  void dispose() {
    _said.dispose();
    _value.dispose();
    _from.dispose();
    _until.dispose();
    super.dispose();
  }

  int? get _fromScene {
    final typed = _from.text.trim();
    if (typed.isEmpty) return 0;
    final number = int.tryParse(typed);
    return number != null && number >= 0 ? number : null;
  }

  /// Whether the until field holds nothing, or a scene after the first one.
  bool get _untilOk {
    final typed = _until.text.trim();
    if (typed.isEmpty) return true;
    final number = int.tryParse(typed);
    return number != null && number >= 1 && number > (_fromScene ?? 0);
  }

  bool get _complete =>
      _subject != _none &&
      _predicate.hasMatch(_said.text.trim()) &&
      (_pointsToEntry ? _object != _none : _value.text.trim().isNotEmpty) &&
      _fromScene != null &&
      _untilOk &&
      (_everyone || _knownTo.isNotEmpty);

  Future<void> _save() async {
    setState(() {
      _tried = true;
      _error = null;
    });
    if (!_complete) return;
    setState(() => _busy = true);
    try {
      final until = _until.text.trim();
      await ref
          .read(canonRepositoryProvider)!
          .state(
            widget.novelId,
            subject: _subject,
            predicate: _said.text.trim(),
            objectEntity: _pointsToEntry ? _object : null,
            objectValue: _pointsToEntry ? null : _value.text.trim(),
            kind: AssertionKind.valueOf(_kind),
            validFrom: _fromScene!,
            validTo: until.isEmpty ? null : int.parse(until),
            knownTo: _everyone ? null : _knownTo.toList(),
          );
      _refresh(ref);
      if (mounted) Navigator.of(context).pop();
    } on AppError catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final entities =
        ref.watch(entitiesProvider(widget.novelId)).value ??
        const <EntityView>[];
    final names = {for (final e in entities) e.id: e.name};
    final characters = [
      for (final e in entities)
        if (e.kind == EntityKind.character) e,
    ];

    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Text(text, style: theme.textTheme.small),
    );

    Widget entry(String key, String value, ValueChanged<String> onChanged) =>
        ShadSelect<String>(
          key: ValueKey(key),
          minWidth: 240,
          initialValue: value,
          onChanged: (v) => setState(() => onChanged(v ?? _none)),
          selectedOptionBuilder: (context, v) =>
              Text(names[v] ?? l10n.canonChoose),
          placeholder: Text(l10n.canonChoose),
          options: [
            for (final e in entities)
              ShadOption(value: e.id, child: Text(e.name)),
          ],
        );

    return ShadDialog(
      title: Text(l10n.canonState),
      constraints: const BoxConstraints(maxWidth: 560),
      scrollable: true,
      actions: [
        ShadButton.ghost(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        ShadButton(
          onPressed: _busy || entities.isEmpty ? null : _save,
          child: Text(_busy ? l10n.saving : l10n.saveChanges),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (entities.isEmpty)
            ShadAlert(description: Text(l10n.canonNoEntities)),
          label(l10n.canonAbout),
          entry('fact-subject', _subject, (v) => _subject = v),
          if (_tried && _subject == _none) ProblemLine(l10n.fieldRequired),
          label(l10n.canonPredicate),
          ShadInput(controller: _said, onChanged: (_) => setState(() {})),
          if ((_tried || _said.text.trim().isNotEmpty) &&
              !_predicate.hasMatch(_said.text.trim()))
            ProblemLine(l10n.canonPredicateInvalid),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final (points, text) in [
                (false, l10n.canonObjectValue),
                (true, l10n.canonObjectEntity),
              ])
                (points == _pointsToEntry
                    ? ShadButton.secondary
                    : ShadButton.ghost)(
                  size: ShadButtonSize.sm,
                  onPressed: () => setState(() => _pointsToEntry = points),
                  child: Text(text),
                ),
            ],
          ),
          if (_pointsToEntry) ...[
            label(l10n.canonEntryLabel),
            entry('fact-object', _object, (v) => _object = v),
            if (_tried && _object == _none) ProblemLine(l10n.fieldRequired),
          ] else ...[
            label(l10n.canonValueLabel),
            ShadInput(controller: _value, onChanged: (_) => setState(() {})),
            if (_tried && _value.text.trim().isEmpty)
              ProblemLine(l10n.fieldRequired),
          ],
          label(l10n.canonKind),
          ShadSelect<String>(
            key: const ValueKey('fact-kind'),
            minWidth: 240,
            initialValue: _kind,
            onChanged: (v) => setState(() => _kind = v ?? _kind),
            selectedOptionBuilder: (context, v) =>
                Text(assertionKindText(l10n, AssertionKind.valueOf(v))),
            options: [
              for (final kind in AssertionKind.values)
                ShadOption(
                  value: kind.name,
                  child: Text(assertionKindText(l10n, kind)),
                ),
            ],
          ),
          label(l10n.canonFromLabel),
          ShadInput(
            controller: _from,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
          if (_fromScene == null) ProblemLine(l10n.storySceneNumber(0)),
          label(l10n.canonUntilLabel),
          ShadInput(
            controller: _until,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
          if (!_untilOk)
            ProblemLine(l10n.storySceneNumber((_fromScene ?? 0) + 1)),
          label(l10n.canonKnownLabel),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ShadSwitch(
              value: _everyone,
              onChanged: (v) => setState(() => _everyone = v),
              label: Text(l10n.canonEveryone),
            ),
          ),
          if (!_everyone) ...[
            for (final character in characters)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: ShadCheckbox(
                  value: _knownTo.contains(character.id),
                  onChanged: (v) => setState(
                    () => v
                        ? _knownTo.add(character.id)
                        : _knownTo.remove(character.id),
                  ),
                  label: Text(character.name),
                ),
              ),
            if (_tried && _knownTo.isEmpty) ProblemLine(l10n.fieldRequired),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            ShadAlert.destructive(description: Text(errorText(l10n, _error!))),
          ],
        ],
      ),
    );
  }
}

class _CloseDialog extends ConsumerStatefulWidget {
  const _CloseDialog({required this.novelId, required this.fact});

  final String novelId;
  final AssertionView fact;

  @override
  ConsumerState<_CloseDialog> createState() => _CloseDialogState();
}

class _CloseDialogState extends ConsumerState<_CloseDialog> {
  final _scene = TextEditingController();
  bool _busy = false;
  AppError? _error;

  @override
  void dispose() {
    _scene.dispose();
    super.dispose();
  }

  int get _earliest => widget.fact.validFrom + 1;

  Future<void> _close() async {
    final scene = int.tryParse(_scene.text.trim());
    if (scene == null || scene < _earliest) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(canonRepositoryProvider)!
          .close(widget.novelId, widget.fact.id, scene);
      _refresh(ref);
      if (mounted) Navigator.of(context).pop();
    } on AppError catch (error) {
      _refresh(ref);
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final number = int.tryParse(_scene.text.trim());
    final valid = number != null && number >= _earliest;
    return ShadDialog(
      title: Text(l10n.canonCloseTitle),
      description: Text(sentenceOf(widget.fact)),
      constraints: const BoxConstraints(maxWidth: 520),
      actions: [
        ShadButton.ghost(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        ShadButton(
          onPressed: valid && !_busy ? _close : null,
          child: Text(l10n.saveChanges),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.storyResolveLabel, style: theme.textTheme.small),
          const SizedBox(height: 4),
          ShadInput(
            controller: _scene,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
          if (_scene.text.trim().isNotEmpty && !valid)
            ProblemLine(l10n.storySceneNumber(_earliest)),
          if (_error != null) ...[
            const SizedBox(height: 12),
            ShadAlert.destructive(description: Text(errorText(l10n, _error!))),
          ],
        ],
      ),
    );
  }
}

class _RetractDialog extends ConsumerStatefulWidget {
  const _RetractDialog({required this.novelId, required this.fact});

  final String novelId;
  final AssertionView fact;

  @override
  ConsumerState<_RetractDialog> createState() => _RetractDialogState();
}

class _RetractDialogState extends ConsumerState<_RetractDialog> {
  bool _busy = false;
  AppError? _error;

  Future<void> _retract() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(canonRepositoryProvider)!
          .retract(widget.novelId, widget.fact.id);
      _refresh(ref);
      if (mounted) Navigator.of(context).pop();
    } on AppError catch (error) {
      _refresh(ref);
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ShadDialog.alert(
      constraints: const BoxConstraints(maxWidth: 560),
      title: Text(l10n.canonRetractTitle),
      description: Text(
        '${sentenceOf(widget.fact)}\n\n${l10n.canonRetractBody}',
      ),
      actions: [
        ShadButton.outline(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        ShadButton.destructive(
          onPressed: _busy ? null : _retract,
          child: Text(l10n.canonRetract),
        ),
      ],
      child: _error == null
          ? null
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ShadAlert.destructive(
                description: Text(errorText(l10n, _error!)),
              ),
            ),
    );
  }
}
