import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/features/bible/story_repository.dart';
import 'package:novelist_app/features/jobs/start_widgets.dart';
import 'package:novelist_app/features/novels/novels_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The plot threads or the foreshadowing, filtered by whether they are still
/// open.
class StoryList extends ConsumerStatefulWidget {
  const StoryList({
    super.key,
    required this.novelId,
    required this.kind,
    required this.canEdit,
  });

  final String novelId;
  final StoryKind kind;
  final bool canEdit;

  @override
  ConsumerState<StoryList> createState() => _StoryListState();
}

enum _Show { open, resolved, all }

class _StoryListState extends ConsumerState<StoryList> {
  _Show _show = _Show.open;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final key = (novelId: widget.novelId, kind: widget.kind);
    final names = {
      _Show.open: l10n.storyOpen,
      _Show.resolved: l10n.storyResolved,
      _Show.all: l10n.storyAll,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Text(
          widget.kind == StoryKind.threads
              ? l10n.threadsHint
              : l10n.foreshadowHint,
          style: theme.textTheme.muted,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final entry in names.entries)
              (entry.key == _show ? ShadButton.secondary : ShadButton.ghost)(
                size: ShadButtonSize.sm,
                onPressed: () => setState(() => _show = entry.key),
                child: Text(entry.value),
              ),
            if (widget.canEdit)
              ShadButton(
                size: ShadButtonSize.sm,
                onPressed: () => showShadDialog<void>(
                  context: context,
                  builder: (_) =>
                      _AddDialog(novelId: widget.novelId, kind: widget.kind),
                ),
                child: Text(l10n.bibleAdd),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: AsyncView<List<ItemView>>(
            value: ref
                .watch(storyItemsProvider(key))
                .whenData(
                  (all) => [
                    for (final item in all)
                      if (_show == _Show.all ||
                          (_show == _Show.open) == (item.resolvedAt == null))
                        item,
                  ],
                ),
            onRetry: () => ref.invalidate(storyItemsProvider(key)),
            empty: EmptyState(message: l10n.bibleEmpty),
            data: (context, items) => ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) => _Card(
                novelId: widget.novelId,
                kind: widget.kind,
                item: items[index],
                canEdit: widget.canEdit,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Card extends ConsumerWidget {
  const _Card({
    required this.novelId,
    required this.kind,
    required this.item,
    required this.canEdit,
  });

  final String novelId;
  final StoryKind kind;
  final ItemView item;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final resolved = item.resolvedAt;
    return ShadCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(item.text, style: theme.textTheme.p),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              ShadBadge.outline(
                child: Text(
                  item.opensAt == 0
                      ? l10n.storyFromStart
                      : l10n.storyOpenedIn(item.opensAt),
                ),
              ),
              if (resolved != null)
                ShadBadge.secondary(
                  child: Text(l10n.storyResolvedIn(resolved)),
                ),
            ],
          ),
          if (canEdit) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                if (resolved == null)
                  ShadButton.outline(
                    size: ShadButtonSize.sm,
                    onPressed: () => showShadDialog<void>(
                      context: context,
                      builder: (_) => _ResolveDialog(
                        novelId: novelId,
                        kind: kind,
                        item: item,
                      ),
                    ),
                    child: Text(l10n.storyResolve),
                  ),
                ShadButton.ghost(
                  size: ShadButtonSize.sm,
                  onPressed: () => showShadDialog<void>(
                    context: context,
                    builder: (_) =>
                        _DeleteDialog(novelId: novelId, kind: kind, item: item),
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

/// A dialog that does one thing and shows why if the server refuses.
mixin _Sends<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool busy = false;
  AppError? error;

  Future<void> send(
    ({String novelId, StoryKind kind}) key,
    Future<void> Function(StoryRepository repo) action,
  ) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await action(ref.read(storyRepositoryProvider)!);
      ref.invalidate(storyItemsProvider(key));
      if (mounted) Navigator.of(context).pop();
    } on AppError catch (refused) {
      ref.invalidate(storyItemsProvider(key));
      if (mounted) setState(() => error = refused);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget? problem(BuildContext context) => error == null
      ? null
      : Padding(
          padding: const EdgeInsets.only(top: 12),
          child: ShadAlert.destructive(
            description: Text(errorText(context.l10n, error!)),
          ),
        );
}

class _AddDialog extends ConsumerStatefulWidget {
  const _AddDialog({required this.novelId, required this.kind});

  final String novelId;
  final StoryKind kind;

  @override
  ConsumerState<_AddDialog> createState() => _AddDialogState();
}

class _AddDialogState extends ConsumerState<_AddDialog> with _Sends {
  final _text = TextEditingController();
  final _scene = TextEditingController();
  bool _tried = false;

  @override
  void dispose() {
    _text.dispose();
    _scene.dispose();
    super.dispose();
  }

  /// The scene typed: 0 when empty; null when it is not a scene number.
  int? get _opensAt {
    final typed = _scene.text.trim();
    if (typed.isEmpty) return 0;
    final number = int.tryParse(typed);
    return number != null && number >= 1 ? number : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final max = ref.watch(limitsProvider)['thread_text'];
    final length = _text.text.runes.length;

    // The fields are read when the button is pressed, not when it was drawn.
    Future<void> save() async {
      setState(() => _tried = true);
      final text = _text.text.trim();
      final opensAt = _opensAt;
      if (text.isEmpty || _text.text.runes.length > max || opensAt == null) {
        return;
      }
      await send(
        (novelId: widget.novelId, kind: widget.kind),
        (repo) =>
            repo.add(widget.novelId, widget.kind, text: text, opensAt: opensAt),
      );
    }

    return ShadDialog(
      title: Text(
        widget.kind == StoryKind.threads
            ? l10n.storyNewThread
            : l10n.storyNewForeshadow,
      ),
      constraints: const BoxConstraints(maxWidth: 560),
      scrollable: true,
      actions: [
        ShadButton.ghost(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        ShadButton(
          onPressed: busy ? null : save,
          child: Text(busy ? l10n.saving : l10n.saveChanges),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.storyTextLabel, style: theme.textTheme.small),
          const SizedBox(height: 6),
          ShadTextarea(
            controller: _text,
            minHeight: 100,
            maxHeight: 240,
            onChanged: (_) => setState(() {}),
          ),
          if (_tried && _text.text.trim().isEmpty)
            ProblemLine(l10n.fieldRequired),
          if (length > max) ProblemLine(l10n.fieldTooLong(max, length)),
          const SizedBox(height: 12),
          Text(l10n.storyOpensLabel, style: theme.textTheme.small),
          const SizedBox(height: 6),
          ShadInput(
            controller: _scene,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
          if (_opensAt == null) ProblemLine(l10n.storySceneNumber(1)),
          ?problem(context),
        ],
      ),
    );
  }
}

class _ResolveDialog extends ConsumerStatefulWidget {
  const _ResolveDialog({
    required this.novelId,
    required this.kind,
    required this.item,
  });

  final String novelId;
  final StoryKind kind;
  final ItemView item;

  @override
  ConsumerState<_ResolveDialog> createState() => _ResolveDialogState();
}

class _ResolveDialogState extends ConsumerState<_ResolveDialog> with _Sends {
  final _scene = TextEditingController();

  @override
  void dispose() {
    _scene.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    // It can only be dealt with after the scene that opened it.
    final earliest = widget.item.opensAt + 1;
    final number = int.tryParse(_scene.text.trim());
    final valid = number != null && number >= earliest;
    return ShadDialog(
      title: Text(l10n.storyResolveTitle),
      description: Text(widget.item.text),
      constraints: const BoxConstraints(maxWidth: 480),
      actions: [
        ShadButton.ghost(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        ShadButton(
          onPressed: !valid || busy
              ? null
              : () {
                  final scene = int.tryParse(_scene.text.trim());
                  if (scene == null || scene < earliest) return;
                  send(
                    (novelId: widget.novelId, kind: widget.kind),
                    (repo) => repo.resolve(
                      widget.novelId,
                      widget.kind,
                      widget.item.id,
                      scene: scene,
                    ),
                  );
                },
          child: Text(l10n.storyResolve),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.storyResolveLabel, style: theme.textTheme.small),
          const SizedBox(height: 6),
          ShadInput(
            controller: _scene,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
          if (_scene.text.trim().isNotEmpty && !valid)
            ProblemLine(l10n.storySceneNumber(earliest)),
          ?problem(context),
        ],
      ),
    );
  }
}

class _DeleteDialog extends ConsumerStatefulWidget {
  const _DeleteDialog({
    required this.novelId,
    required this.kind,
    required this.item,
  });

  final String novelId;
  final StoryKind kind;
  final ItemView item;

  @override
  ConsumerState<_DeleteDialog> createState() => _DeleteDialogState();
}

class _DeleteDialogState extends ConsumerState<_DeleteDialog> with _Sends {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ShadDialog.alert(
      constraints: const BoxConstraints(maxWidth: 560),
      title: Text(l10n.storyDeleteTitle),
      description: Text(l10n.storyDeleteBody),
      actions: [
        ShadButton.outline(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        ShadButton.destructive(
          onPressed: busy
              ? null
              : () => send(
                  (novelId: widget.novelId, kind: widget.kind),
                  (repo) =>
                      repo.delete(widget.novelId, widget.kind, widget.item.id),
                ),
          child: Text(l10n.bibleDelete),
        ),
      ],
      child: problem(context),
    );
  }
}
