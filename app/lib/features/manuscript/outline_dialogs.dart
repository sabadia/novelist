import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/features/adult/adult.dart';
import 'package:novelist_app/features/adult/adult_widgets.dart';
import 'package:novelist_app/features/manuscript/manuscript_repository.dart';
import 'package:novelist_app/features/manuscript/outline_page.dart';
import 'package:novelist_app/features/novels/novels_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Adds a chapter, or edits [chapter]'s title and outline.
Future<void> showChapterDialog(
  BuildContext context, {
  required String novelId,
  ChapterView? chapter,
}) {
  return showShadDialog<void>(
    context: context,
    builder: (_) => _ChapterDialog(novelId: novelId, chapter: chapter),
  );
}

/// Adds a scene to the chapter, or edits [scene]'s brief.
Future<void> showSceneDialog(
  BuildContext context, {
  required String novelId,
  required String chapterId,
  SceneSummary? scene,
}) {
  return showShadDialog<void>(
    context: context,
    builder: (_) =>
        _SceneDialog(novelId: novelId, chapterId: chapterId, scene: scene),
  );
}

class _ChapterDialog extends ConsumerStatefulWidget {
  const _ChapterDialog({required this.novelId, this.chapter});

  final String novelId;
  final ChapterView? chapter;

  @override
  ConsumerState<_ChapterDialog> createState() => _ChapterDialogState();
}

class _ChapterDialogState extends ConsumerState<_ChapterDialog> {
  late final _title = TextEditingController(text: widget.chapter?.title ?? '');
  late final _outline = TextEditingController(
    text: widget.chapter?.outline ?? '',
  );
  bool _busy = false;
  AppError? _error;

  @override
  void dispose() {
    _title.dispose();
    _outline.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final repo = ref.read(manuscriptRepositoryProvider)!;
      final chapter = widget.chapter;
      if (chapter == null) {
        await repo.addChapter(
          widget.novelId,
          title: _title.text.trim(),
          outline: _outline.text,
        );
      } else {
        await repo.editChapter(
          widget.novelId,
          chapter.id,
          version: chapter.version,
          title: _title.text.trim(),
          outline: _outline.text,
        );
      }
      refreshOutline(ref, widget.novelId);
      ref.invalidate(novelProvider(widget.novelId));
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
    final editing = widget.chapter != null;
    return ShadDialog(
      title: Text(editing ? l10n.editChapter : l10n.newChapter),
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
          Text(l10n.chapterTitleLabel, style: theme.textTheme.small),
          const SizedBox(height: 6),
          ShadInput(controller: _title),
          const SizedBox(height: 12),
          Text(l10n.chapterOutlineLabel, style: theme.textTheme.small),
          const SizedBox(height: 6),
          ShadTextarea(controller: _outline, minHeight: 120, maxHeight: 280),
          if (_error != null) ...[
            const SizedBox(height: 12),
            ShadAlert.destructive(
              description: Text(structureErrorText(context, _error!)),
            ),
          ],
        ],
      ),
    );
  }
}

class _SceneDialog extends ConsumerStatefulWidget {
  const _SceneDialog({
    required this.novelId,
    required this.chapterId,
    this.scene,
  });

  final String novelId;
  final String chapterId;
  final SceneSummary? scene;

  @override
  ConsumerState<_SceneDialog> createState() => _SceneDialogState();
}

class _SceneDialogState extends ConsumerState<_SceneDialog> {
  late final _brief = TextEditingController(text: widget.scene?.brief ?? '');
  late int? _heat = widget.scene?.heat;
  bool _busy = false;
  AppError? _error;

  @override
  void dispose() {
    _brief.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final repo = ref.read(manuscriptRepositoryProvider)!;
      final scene = widget.scene;
      if (scene == null) {
        await repo.addScene(
          widget.novelId,
          widget.chapterId,
          brief: _brief.text,
          heat: _heat,
        );
      } else {
        await repo.editScene(
          widget.novelId,
          scene.id,
          version: scene.version,
          brief: _brief.text,
          heat: _heat,
          clearHeat: _heat == null && scene.heat != null,
        );
      }
      refreshOutline(ref, widget.novelId);
      if (mounted) Navigator.of(context).pop();
    } on AppError catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Heat is offered only for an explicit novel, to a token allowed them.
  bool get _showHeat {
    final novel = ref.watch(novelProvider(widget.novelId)).value;
    return ref.watch(adultAvailableProvider) &&
        novel != null &&
        isExplicit(novel);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    return ShadDialog(
      title: Text(widget.scene == null ? l10n.newScene : l10n.editScene),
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
          Text(l10n.sceneBriefLabel, style: theme.textTheme.small),
          const SizedBox(height: 6),
          ShadTextarea(controller: _brief, minHeight: 120, maxHeight: 280),
          if (_showHeat) ...[
            const SizedBox(height: 12),
            Text(l10n.heatLabel, style: theme.textTheme.small),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final level in <int?>[null, 0, 1, 2, 3, 4])
                  (level == _heat ? ShadButton.new : ShadButton.outline)(
                    size: ShadButtonSize.sm,
                    onPressed: () => setState(() => _heat = level),
                    child: Text(
                      level == null ? l10n.heatNone : l10n.heatLevel(level),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(l10n.heatNote, style: theme.textTheme.muted),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            ShadAlert.destructive(
              description: Text(structureErrorText(context, _error!)),
            ),
          ],
        ],
      ),
    );
  }
}
