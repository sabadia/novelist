import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/features/bible/bible_repository.dart';
import 'package:novelist_app/features/jobs/start_widgets.dart';
import 'package:novelist_app/features/novels/novels_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

String kindName(AppLocalizations l10n, EntityKind kind) {
  if (kind == EntityKind.location) return l10n.kindLocation;
  if (kind == EntityKind.item) return l10n.kindItem;
  if (kind == EntityKind.group) return l10n.kindGroup;
  return l10n.kindCharacter;
}

/// Adds an entry of [kind], or edits [entity].
Future<void> showEntityDialog(
  BuildContext context, {
  required String novelId,
  required EntityKind kind,
  EntityView? entity,
}) {
  return showShadDialog<void>(
    context: context,
    builder: (_) => _EntityDialog(novelId: novelId, kind: kind, entity: entity),
  );
}

/// The other names typed, one per line, without blanks.
List<String> aliasLines(String text) => [
  for (final line in text.split('\n'))
    if (line.trim().isNotEmpty) line.trim(),
];

class _EntityDialog extends ConsumerStatefulWidget {
  const _EntityDialog({required this.novelId, required this.kind, this.entity});

  final String novelId;
  final EntityKind kind;
  final EntityView? entity;

  @override
  ConsumerState<_EntityDialog> createState() => _EntityDialogState();
}

class _EntityDialogState extends ConsumerState<_EntityDialog> {
  late final _name = TextEditingController(text: widget.entity?.name ?? '');
  late final _aliases = TextEditingController(
    text: widget.entity?.aliases.join('\n') ?? '',
  );
  late final _description = TextEditingController(
    text: widget.entity?.description ?? '',
  );

  /// The version a save is based on.
  late int _version = widget.entity?.version ?? 0;
  bool _busy = false;
  bool _tried = false;
  AppError? _error;

  @override
  void dispose() {
    _name.dispose();
    _aliases.dispose();
    _description.dispose();
    super.dispose();
  }

  Map<String, String> _problems(AppLocalizations l10n) {
    final limits = ref.read(limitsProvider);
    final found = <String, String>{};
    final name = _name.text.trim();
    final nameMax = limits['entity_name'];
    if (name.isEmpty) {
      found['name'] = l10n.fieldRequired;
    } else if (name.runes.length > nameMax) {
      found['name'] = l10n.fieldTooLong(nameMax, name.runes.length);
    }
    final aliases = aliasLines(_aliases.text);
    final aliasMax = limits['aliases_per_entity'];
    if (aliases.length > aliasMax) {
      found['aliases'] = l10n.bibleAliasesTooMany(aliasMax);
    } else {
      for (final alias in aliases) {
        if (alias.runes.length > nameMax) {
          found['aliases'] = l10n.fieldTooLong(nameMax, alias.runes.length);
        }
      }
    }
    final length = _description.text.runes.length;
    final descriptionMax = limits['entity_description'];
    if (length > descriptionMax) {
      found['description'] = l10n.fieldTooLong(descriptionMax, length);
    }
    return found;
  }

  Future<void> _save() async {
    setState(() {
      _tried = true;
      _error = null;
    });
    if (_problems(context.l10n).isNotEmpty) return;
    setState(() => _busy = true);
    final repo = ref.read(bibleRepositoryProvider)!;
    final entity = widget.entity;
    try {
      if (entity == null) {
        await repo.create(
          widget.novelId,
          kind: widget.kind,
          name: _name.text.trim(),
          aliases: aliasLines(_aliases.text),
          description: _description.text,
        );
      } else {
        await repo.update(
          widget.novelId,
          entity.id,
          version: _version,
          name: _name.text.trim(),
          aliases: aliasLines(_aliases.text),
          description: _description.text,
        );
      }
      ref.invalidate(entitiesProvider(widget.novelId));
      if (mounted) Navigator.of(context).pop();
    } on AppError catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Fills the form with what the server has now.
  Future<void> _loadTheirs() async {
    try {
      final latest = await ref
          .read(bibleRepositoryProvider)!
          .entity(widget.novelId, widget.entity!.id);
      if (!mounted) return;
      setState(() {
        _name.text = latest.name;
        _aliases.text = latest.aliases.join('\n');
        _description.text = latest.description;
        _version = latest.version;
        _error = null;
      });
      ref.invalidate(entitiesProvider(widget.novelId));
    } on AppError catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final problems = _problems(l10n);
    // "Required" only once saving was tried; "too long" as soon as it is.
    String? shown(String field) {
      final problem = problems[field];
      if (problem == null) return null;
      return _tried || problem != l10n.fieldRequired ? problem : null;
    }

    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Text(text, style: theme.textTheme.small),
    );

    final stale = _error?.kind == AppErrorKind.stale;
    return ShadDialog(
      title: Text(
        widget.entity == null
            ? '${l10n.bibleNew}: ${kindName(l10n, widget.kind)}'
            : widget.entity!.name,
      ),
      constraints: const BoxConstraints(maxWidth: 560),
      scrollable: true,
      actions: [
        ShadButton.ghost(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        ShadButton(
          onPressed: _busy ? null : _save,
          child: Text(_busy ? l10n.saving : l10n.saveChanges),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          label(l10n.bibleNameLabel),
          ShadInput(controller: _name, onChanged: (_) => setState(() {})),
          if (shown('name') != null) ProblemLine(shown('name')!),
          label(l10n.bibleAliasesLabel),
          ShadTextarea(
            controller: _aliases,
            minHeight: 80,
            maxHeight: 160,
            onChanged: (_) => setState(() {}),
          ),
          if (shown('aliases') != null) ProblemLine(shown('aliases')!),
          label(l10n.bibleDescriptionLabel),
          ShadTextarea(
            controller: _description,
            minHeight: 120,
            maxHeight: 280,
            onChanged: (_) => setState(() {}),
          ),
          if (shown('description') != null) ProblemLine(shown('description')!),
          if (_error != null) ...[
            const SizedBox(height: 12),
            ShadAlert.destructive(
              description: Text(
                stale ? l10n.bibleStale : errorText(l10n, _error!),
              ),
            ),
            if (stale) ...[
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ShadButton.outline(
                  size: ShadButtonSize.sm,
                  onPressed: _loadTheirs,
                  child: Text(l10n.bibleLoadTheirs),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
