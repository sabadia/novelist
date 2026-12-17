import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/core/branch.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/design/typography.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/manuscript/conflict_dialog.dart';
import 'package:novelist_app/features/manuscript/drafts.dart';
import 'package:novelist_app/features/manuscript/manuscript_repository.dart';
import 'package:novelist_app/features/manuscript/paragraph_diff.dart';
import 'package:novelist_app/features/manuscript/reader_page.dart';
import 'package:novelist_app/features/manuscript/reader_settings.dart';
import 'package:novelist_app/features/manuscript/revise_dialog.dart';
import 'package:novelist_app/features/manuscript/revisions_panel.dart';
import 'package:novelist_app/features/novels/novel_overview.dart';
import 'package:novelist_app/features/novels/novels_repository.dart';
import 'package:novelist_app/features/shell/app_shell.dart'
    show isApplePlatform;
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Writing: pick a scene, edit its prose as plain text, save it as a new
/// revision, and look back through the revisions. Saving is explicit (nothing
/// is sent while typing); what is typed and not saved is kept in memory when
/// moving between scenes and is offered back.
class WritePage extends ConsumerStatefulWidget {
  const WritePage({super.key, required this.novelId, this.sceneId});

  final String novelId;
  final String? sceneId;

  @override
  ConsumerState<WritePage> createState() => _WritePageState();
}

class _WritePageState extends ConsumerState<WritePage> {
  /// Bumped when the editor must start again from the server's text.
  int _epoch = 0;
  final _dirty = ValueNotifier<bool>(false);
  bool _showHistory = false;

  @override
  void dispose() {
    _dirty.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final outline = ref.watch(outlineProvider(widget.novelId));
    return AsyncView<Outline>(
      value: outline,
      onRetry: () => ref.invalidate(outlineProvider(widget.novelId)),
      isEmpty: (o) => !o.chapters.any((c) => c.scenes.isNotEmpty),
      empty: EmptyState(message: l10n.writeNoScenes),
      data: (context, data) {
        SceneSummary? scene;
        var chapterNumber = 0;
        var sceneNumber = 0;
        for (final chapter in data.chapters) {
          for (final candidate in chapter.scenes) {
            if (candidate.id == widget.sceneId) {
              scene = candidate;
              chapterNumber = chapter.ordinal;
              sceneNumber = candidate.ordinal;
            }
          }
        }
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ScenePicker(
                novelId: widget.novelId,
                outline: data,
                current: scene,
                label: scene == null
                    ? l10n.writePickScene
                    : '${l10n.chapterLabel(chapterNumber)} · ${l10n.sceneLabel(sceneNumber)}',
              ),
              const SizedBox(height: 12),
              Expanded(
                child: scene == null
                    ? EmptyState(message: l10n.writePickScene)
                    : _Workspace(
                        key: ValueKey('${scene.id}#$_epoch'),
                        novelId: widget.novelId,
                        scene: scene,
                        dirty: _dirty,
                        showHistory: _showHistory,
                        onToggleHistory: () =>
                            setState(() => _showHistory = !_showHistory),
                        onReload: () => setState(() => _epoch++),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ScenePicker extends StatelessWidget {
  const _ScenePicker({
    required this.novelId,
    required this.outline,
    required this.current,
    required this.label,
  });

  final String novelId;
  final Outline outline;
  final SceneSummary? current;
  final String label;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: ShadButton.outline(
          trailing: const Icon(LucideIcons.chevronsUpDown, size: 16),
          onPressed: () async {
            final chosen = await showShadDialog<String>(
              context: context,
              builder: (_) =>
                  _SceneList(outline: outline, current: current?.id),
            );
            if (chosen != null && context.mounted) {
              context.go('/novels/$novelId/write?scene=$chosen');
            }
          },
          // A button lays its label out without a limit, so a long chapter title at
          // large text would run off the side: cap it and cut with an ellipsis.
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: (box.maxWidth - 72).clamp(40, 600),
            ),
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
      ),
    );
  }
}

class _SceneList extends StatelessWidget {
  const _SceneList({required this.outline, required this.current});

  final Outline outline;
  final String? current;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    // One flat list so a novel of hundreds of scenes is built lazily.
    final rows = <Object>[];
    for (final chapter in outline.chapters) {
      rows.add(chapter);
      rows.addAll(chapter.scenes);
    }
    return ShadDialog(
      title: Text(l10n.writePickScene),
      constraints: const BoxConstraints(maxWidth: 520, maxHeight: 640),
      child: SizedBox(
        height: 420,
        child: ListView.builder(
          itemCount: rows.length,
          itemBuilder: (context, index) {
            final row = rows[index];
            if (row is ChapterView) {
              final title = row.title.trim().isEmpty ? '' : ' · ${row.title}';
              return Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
                child: Text(
                  '${l10n.chapterLabel(row.ordinal)}$title',
                  style: theme.textTheme.large,
                ),
              );
            }
            final scene = row as SceneSummary;
            return Semantics(
              button: true,
              selected: scene.id == current,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(context).pop(scene.id),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 8,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.sceneLabel(scene.ordinal),
                          style: scene.id == current
                              ? theme.textTheme.small.copyWith(
                                  fontWeight: FontWeight.w700,
                                )
                              : theme.textTheme.small,
                        ),
                      ),
                      scene.revisionId != null
                          ? ShadBadge.secondary(child: Text(l10n.sceneWritten))
                          : ShadBadge.outline(
                              child: Text(l10n.sceneNotWritten),
                            ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Loads the scene's prose, then hands it to the editor.
class _Workspace extends ConsumerWidget {
  const _Workspace({
    super.key,
    required this.novelId,
    required this.scene,
    required this.dirty,
    required this.showHistory,
    required this.onToggleHistory,
    required this.onReload,
  });

  final String novelId;
  final SceneSummary scene;
  final ValueNotifier<bool> dirty;
  final bool showHistory;
  final VoidCallback onToggleHistory;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final key = (novelId: novelId, sceneId: scene.id);
    final text = ref.watch(sceneTextProvider(key));
    final session = ref.watch(sessionProvider).value;
    final canEdit =
        session is SignedIn &&
        session.identity.can(Role.editor, novelId: novelId);
    // Once loaded, a refresh in the background must not replace the editor.
    if (text.hasValue) {
      return LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= 1000;
          final editor = _Editor(
            novelId: novelId,
            scene: scene,
            head: text.value,
            canEdit: canEdit,
            dirty: dirty,
            onReload: onReload,
          );
          final history = RevisionsPanel(
            novelId: novelId,
            sceneId: scene.id,
            canEdit: canEdit,
            dirty: dirty,
            onRestore: (id) async {
              final repo = ref.read(manuscriptRepositoryProvider)!;
              final old = await repo.revision(novelId, scene.id, id);
              final head = text.value;
              await repo.saveText(
                novelId,
                scene.id,
                baseRevisionId: head?.id,
                text: old.text,
              );
              ref.invalidate(revisionsProvider(key));
              ref.invalidate(outlineProvider(novelId));
              ref.invalidate(novelStatsProvider(novelId));
              await ref.refresh(sceneTextProvider(key).future).then((_) {});
              onReload();
            },
          );
          if (wide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: editor),
                const SizedBox(width: 24),
                SizedBox(width: 360, child: history),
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
                  onPressed: onToggleHistory,
                  child: Text(showHistory ? l10n.tabWrite : l10n.historyTitle),
                ),
              ),
              Expanded(child: showHistory ? history : editor),
            ],
          );
        },
      );
    }
    return AsyncView<RevisionView?>(
      value: text,
      onRetry: () => ref.invalidate(sceneTextProvider(key)),
      isEmpty: (_) => false,
      data: (context, _) => const SizedBox.shrink(),
    );
  }
}

class _Editor extends ConsumerStatefulWidget {
  const _Editor({
    required this.novelId,
    required this.scene,
    required this.head,
    required this.canEdit,
    required this.dirty,
    required this.onReload,
  });

  final String novelId;
  final SceneSummary scene;

  /// The prose as the server had it when the editor opened; null if none.
  final RevisionView? head;
  final bool canEdit;
  final ValueNotifier<bool> dirty;
  final VoidCallback onReload;

  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  late final TextEditingController _controller;
  late String _savedText = widget.head?.text ?? '';
  late String? _baseId = widget.head?.id;
  Draft? _offeredDraft;
  bool _saving = false;
  String? _message;
  AppError? _error;
  String? _problem;

  String get _draftKey => draftKey(
    ref.read(selectedBranchesProvider)[widget.novelId],
    widget.scene.id,
  );

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _savedText)
      ..addListener(_changed);
    final draft = ref.read(draftsProvider)[_draftKey];
    if (draft != null && draft.text != _savedText) _offeredDraft = draft;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => widget.dirty.value = false,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isDirty => _controller.text != _savedText;

  void _changed() {
    final key = _draftKey;
    final drafts = ref.read(draftsProvider.notifier);
    if (_isDirty) {
      drafts.keep(key, Draft(text: _controller.text, baseRevisionId: _baseId));
    } else {
      drafts.drop(key);
    }
    if (widget.dirty.value != _isDirty) widget.dirty.value = _isDirty;
    setState(() {
      _message = null;
      _problem = null;
    });
  }

  String? _validate(String text) {
    final l10n = context.l10n;
    if (text.trim().isEmpty) return l10n.writeEmpty;
    final max = ref.read(limitsProvider)['prose'];
    final count = text.runes.length;
    if (count > max) return l10n.writeTooLong(count, max);
    return null;
  }

  /// Saves the text. [base] overrides the revision it is saved on top of (used
  /// after a conflict); its `id` is null when the scene has no prose now.
  Future<void> _save({({String? id})? base, int attempt = 0}) async {
    if (!widget.canEdit || _saving) return;
    final text = _controller.text;
    final problem = _validate(text);
    if (problem != null) {
      setState(() => _problem = problem);
      return;
    }
    if (!_isDirty && base == null) {
      setState(() => _message = context.l10n.writeNoChanges);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
      _message = null;
    });
    final l10n = context.l10n;
    try {
      final saved = await ref
          .read(manuscriptRepositoryProvider)!
          .saveText(
            widget.novelId,
            widget.scene.id,
            baseRevisionId: base != null ? base.id : _baseId,
            text: text,
          );
      ref.read(draftsProvider.notifier).drop(_draftKey);
      _savedText = text;
      _baseId = saved.id;
      widget.dirty.value = false;
      final key = (novelId: widget.novelId, sceneId: widget.scene.id);
      ref.invalidate(revisionsProvider(key));
      ref.invalidate(outlineProvider(widget.novelId));
      ref.invalidate(novelStatsProvider(widget.novelId));
      ref.invalidate(sceneTextProvider(key));
      if (mounted) setState(() => _message = l10n.writeSavedAs(saved.words));
    } on AppError catch (error) {
      if (error.kind == AppErrorKind.stale && attempt < 3 && mounted) {
        await _resolveConflict(error, attempt);
      } else if (mounted) {
        setState(() => _error = error);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _resolveConflict(AppError error, int attempt) async {
    final repo = ref.read(manuscriptRepositoryProvider)!;
    final current = error.extra['current_revision'];
    final theirsId = current is String ? current : null;
    Future<String> theirs() async {
      if (theirsId == null) return '';
      try {
        return (await repo.text(widget.novelId, widget.scene.id)).text;
      } on AppError catch (e) {
        if (e.kind == AppErrorKind.notFound) return '';
        rethrow;
      }
    }

    final future = theirs();
    final choice = await showConflictDialog(
      context,
      mine: _controller.text,
      theirs: future,
    );
    if (!mounted) return;
    switch (choice) {
      case ConflictChoice.keepMine:
        setState(() => _saving = false);
        await _save(base: (id: theirsId), attempt: attempt + 1);
      case ConflictChoice.takeTheirs:
        ref.read(draftsProvider.notifier).drop(_draftKey);
        final key = (novelId: widget.novelId, sceneId: widget.scene.id);
        await ref.refresh(sceneTextProvider(key).future).then((_) {});
        ref.invalidate(revisionsProvider(key));
        widget.dirty.value = false;
        widget.onReload();
      case ConflictChoice.keepEditing || null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final text = _controller.text;
    final apple = isApplePlatform();
    final isNew = widget.head == null;
    return CallbackShortcuts(
      bindings: {
        SingleActivator(
          LogicalKeyboardKey.keyS,
          control: !apple,
          meta: apple,
        ): () =>
            _save(),
      },
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.scene.brief.trim().isEmpty
                  ? l10n.writeBriefEmpty
                  : l10n.writeBrief(widget.scene.brief),
              style: theme.textTheme.muted,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            if (!widget.canEdit) ...[
              ShadAlert(description: Text(l10n.writeReadOnly)),
              const SizedBox(height: 8),
            ],
            if (_offeredDraft != null) ...[
              ShadAlert(
                description: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(l10n.writeDraftKept),
                    ShadButton.outline(
                      size: ShadButtonSize.sm,
                      onPressed: () {
                        final draft = _offeredDraft!;
                        _baseId = draft.baseRevisionId;
                        _controller.text = draft.text;
                        setState(() => _offeredDraft = null);
                      },
                      child: Text(l10n.writeDraftRestore),
                    ),
                    ShadButton.ghost(
                      size: ShadButtonSize.sm,
                      onPressed: () {
                        ref.read(draftsProvider.notifier).drop(_draftKey);
                        setState(() => _offeredDraft = null);
                      },
                      child: Text(l10n.writeDraftDiscard),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
            if (isNew && widget.canEdit) ...[
              Text(l10n.writeNotWrittenYet, style: theme.textTheme.muted),
              const SizedBox(height: 8),
            ],
            ShadTextarea(
              controller: _controller,
              readOnly: !widget.canEdit,
              minHeight: 360,
              maxHeight: 1200,
              style: proseStyle(
                fontSize: ref.watch(readerSettingsProvider).fontSize,
                color: theme.colorScheme.foreground,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.writeWordsChars(wordCount(text), text.runes.length),
                    style: theme.textTheme.muted,
                  ),
                ),
                if (_isDirty)
                  ShadBadge.secondary(child: Text(l10n.writeUnsaved)),
              ],
            ),
            if (_problem != null) ...[
              const SizedBox(height: 6),
              Text(
                _problem!,
                style: theme.textTheme.small.copyWith(
                  color: theme.colorScheme.destructive,
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 6),
              ShadAlert.destructive(
                description: Text(
                  _error!.kind == AppErrorKind.stale
                      ? l10n.changedElsewhere
                      : errorText(l10n, _error!),
                ),
              ),
            ],
            if (_message != null) ...[
              const SizedBox(height: 6),
              Text(_message!, style: theme.textTheme.small),
            ],
            if (widget.canEdit) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ShadButton(
                    onPressed: _saving ? null : () => _save(),
                    child: Text(_saving ? l10n.writeSaving : l10n.writeSave),
                  ),
                  if (!isNew)
                    ShadButton.outline(
                      onPressed: _isDirty
                          ? null
                          : () => showReviseDialog(
                              context,
                              novelId: widget.novelId,
                              sceneId: widget.scene.id,
                            ),
                      child: Text(l10n.reviseButton),
                    ),
                ],
              ),
              if (_isDirty && !isNew) ...[
                const SizedBox(height: 4),
                Text(l10n.reviseNeedsSave, style: theme.textTheme.muted),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
