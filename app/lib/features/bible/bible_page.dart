import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/bible/bible_repository.dart';
import 'package:novelist_app/features/bible/entity_dialog.dart';
import 'package:novelist_app/features/bible/line_list.dart';
import 'package:novelist_app/features/bible/story_list.dart';
import 'package:novelist_app/features/bible/story_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The story bible: who and what is in the story, the rules of its world and
/// its arcs.
class BiblePage extends ConsumerStatefulWidget {
  const BiblePage({super.key, required this.novelId});

  final String novelId;

  @override
  ConsumerState<BiblePage> createState() => _BiblePageState();
}

enum _Part {
  characters,
  places,
  items,
  groups,
  rules,
  arcs,
  threads,
  foreshadowing,
}

class _BiblePageState extends ConsumerState<BiblePage> {
  _Part _part = _Part.characters;

  static EntityKind? _kindOf(_Part part) => switch (part) {
    _Part.characters => EntityKind.character,
    _Part.places => EntityKind.location,
    _Part.items => EntityKind.item,
    _Part.groups => EntityKind.group,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = ref.watch(sessionProvider).value;
    final canEdit =
        session is SignedIn &&
        session.identity.can(Role.editor, novelId: widget.novelId);
    final names = {
      _Part.characters: l10n.bibleCharacters,
      _Part.places: l10n.biblePlaces,
      _Part.items: l10n.bibleItems,
      _Part.groups: l10n.bibleGroups,
      _Part.rules: l10n.bibleRules,
      _Part.arcs: l10n.bibleArcs,
      _Part.threads: l10n.bibleThreads,
      _Part.foreshadowing: l10n.bibleForeshadowing,
    };
    final kind = _kindOf(_part);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in names.entries)
                (entry.key == _part
                    ? ShadButton.secondary
                    : ShadButton.outline)(
                  size: ShadButtonSize.sm,
                  onPressed: () => setState(() => _part = entry.key),
                  child: Text(entry.value),
                ),
              if (kind != null && canEdit)
                ShadButton(
                  size: ShadButtonSize.sm,
                  onPressed: () => showEntityDialog(
                    context,
                    novelId: widget.novelId,
                    kind: kind,
                  ),
                  child: Text(l10n.bibleAdd),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _part == _Part.threads || _part == _Part.foreshadowing
                ? StoryList(
                    key: ValueKey(_part),
                    novelId: widget.novelId,
                    kind: _part == _Part.threads
                        ? StoryKind.threads
                        : StoryKind.foreshadowing,
                    canEdit: canEdit,
                  )
                : kind == null
                ? LineList(
                    key: ValueKey(_part),
                    novelId: widget.novelId,
                    which: _part == _Part.rules
                        ? BibleList.rules
                        : BibleList.arcs,
                    canEdit: canEdit,
                  )
                : _Entities(
                    novelId: widget.novelId,
                    kind: kind,
                    canEdit: canEdit,
                  ),
          ),
        ],
      ),
    );
  }
}

class _Entities extends ConsumerWidget {
  const _Entities({
    required this.novelId,
    required this.kind,
    required this.canEdit,
  });

  final String novelId;
  final EntityKind kind;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AsyncView<List<EntityView>>(
      value: ref
          .watch(entitiesProvider(novelId))
          .whenData(
            (all) => [
              for (final e in all)
                if (e.kind == kind) e,
            ]..sort((a, b) => a.name.compareTo(b.name)),
          ),
      onRetry: () => ref.invalidate(entitiesProvider(novelId)),
      empty: EmptyState(message: l10n.bibleEmpty),
      data: (context, entities) => ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 12),
        itemCount: entities.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) => _EntityCard(
          novelId: novelId,
          entity: entities[index],
          canEdit: canEdit,
        ),
      ),
    );
  }
}

class _EntityCard extends ConsumerWidget {
  const _EntityCard({
    required this.novelId,
    required this.entity,
    required this.canEdit,
  });

  final String novelId;
  final EntityView entity;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final aliases = entity.aliases;
    final description = entity.description;
    return ShadCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(entity.name, style: theme.textTheme.large),
          if (aliases.isNotEmpty)
            Text(
              l10n.bibleAliases(aliases.join(', ')),
              style: theme.textTheme.muted,
            ),
          if (description.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(description, style: theme.textTheme.p),
          ],
          if (canEdit) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ShadButton.outline(
                  size: ShadButtonSize.sm,
                  onPressed: () => showEntityDialog(
                    context,
                    novelId: novelId,
                    kind: entity.kind,
                    entity: entity,
                  ),
                  child: Text(l10n.bibleEdit),
                ),
                ShadButton.ghost(
                  size: ShadButtonSize.sm,
                  onPressed: () => showShadDialog<void>(
                    context: context,
                    builder: (_) =>
                        _DeleteEntity(novelId: novelId, entity: entity),
                  ),
                  child: Text(l10n.bibleDelete),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DeleteEntity extends ConsumerStatefulWidget {
  const _DeleteEntity({required this.novelId, required this.entity});

  final String novelId;
  final EntityView entity;

  @override
  ConsumerState<_DeleteEntity> createState() => _DeleteEntityState();
}

class _DeleteEntityState extends ConsumerState<_DeleteEntity> {
  bool _busy = false;
  AppError? _error;

  Future<void> _delete() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(bibleRepositoryProvider)!
          .delete(
            widget.novelId,
            widget.entity.id,
            version: widget.entity.version,
          );
      ref.invalidate(entitiesProvider(widget.novelId));
      if (mounted) Navigator.of(context).pop();
    } on AppError catch (error) {
      // The list may be what is out of date.
      ref.invalidate(entitiesProvider(widget.novelId));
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
      title: Text(l10n.bibleDeleteTitle(widget.entity.name)),
      description: Text(l10n.bibleDeleteBody),
      actions: [
        ShadButton.outline(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        ShadButton.destructive(
          onPressed: _busy ? null : _delete,
          child: Text(l10n.bibleDelete),
        ),
      ],
      child: _error == null
          ? null
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ShadAlert.destructive(
                description: Text(
                  _error!.kind == AppErrorKind.stale
                      ? l10n.bibleStale
                      : errorText(l10n, _error!),
                ),
              ),
            ),
    );
  }
}
