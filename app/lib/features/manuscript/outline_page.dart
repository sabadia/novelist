import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/design/pressable.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/features/adult/adult.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/manuscript/manuscript_repository.dart';
import 'package:novelist_app/features/manuscript/outline_dialogs.dart';
import 'package:novelist_app/features/novels/novel_overview.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The chapters of a novel and the scenes in them. The list is built lazily,
/// so a novel of hundreds of chapters scrolls as smoothly as a short one.
class OutlinePage extends ConsumerStatefulWidget {
  const OutlinePage({super.key, required this.novelId});

  final String novelId;

  @override
  ConsumerState<OutlinePage> createState() => _OutlinePageState();
}

class _OutlinePageState extends ConsumerState<OutlinePage> {
  final Set<String> _open = {};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final outline = ref.watch(outlineProvider(widget.novelId));
    final session = ref.watch(sessionProvider).value;
    final canEdit =
        session is SignedIn &&
        session.identity.can(Role.editor, novelId: widget.novelId);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (canEdit)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ShadButton(
                size: ShadButtonSize.sm,
                onPressed: () =>
                    showChapterDialog(context, novelId: widget.novelId),
                child: Text(l10n.addChapter),
              ),
            ),
          const SizedBox(height: 12),
          Expanded(
            child: AsyncView<Outline>(
              value: outline,
              onRetry: () => ref.invalidate(outlineProvider(widget.novelId)),
              isEmpty: (o) => o.chapters.isEmpty,
              empty: EmptyState(message: l10n.outlineEmpty),
              data: (context, data) {
                final chapters = data.chapters;
                return ListView.separated(
                  // The first line is the note about adding at the end; it
                  // scrolls away with the list, so big text never squeezes it.
                  itemCount: chapters.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, position) {
                    if (position == 0) {
                      return Text(
                        l10n.outlineNoReorder,
                        style: theme.textTheme.muted,
                      );
                    }
                    final index = position - 1;
                    final chapter = chapters[index];
                    return _ChapterCard(
                      novelId: widget.novelId,
                      chapter: chapter,
                      isLast: index == chapters.length - 1,
                      canEdit: canEdit,
                      open: _open.contains(chapter.id),
                      onToggle: () => setState(() {
                        if (!_open.remove(chapter.id)) _open.add(chapter.id);
                      }),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ChapterCard extends ConsumerWidget {
  const _ChapterCard({
    required this.novelId,
    required this.chapter,
    required this.isLast,
    required this.canEdit,
    required this.open,
    required this.onToggle,
  });

  final String novelId;
  final ChapterView chapter;
  final bool isLast;
  final bool canEdit;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final scenes = chapter.scenes.toList();
    final title = chapter.title.trim().isEmpty
        ? l10n.untitledChapter
        : chapter.title;
    return ShadCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Pressable(
            onTap: onToggle,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.chapterLabel(chapter.ordinal),
                        style: theme.textTheme.muted,
                      ),
                      Text(title, style: theme.textTheme.large),
                    ],
                  ),
                ),
                if (chapter.summaryStale == true)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ShadBadge.destructive(
                      child: Text(l10n.summaryStale),
                    ),
                  ),
                Text(
                  l10n.scenesCount(scenes.length),
                  style: theme.textTheme.muted,
                ),
                const SizedBox(width: 8),
                Icon(
                  open ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                  size: 16,
                  semanticLabel: open ? l10n.collapse : l10n.expand,
                ),
              ],
            ),
          ),
          if (chapter.outline.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              chapter.outline,
              maxLines: open ? null : 3,
              overflow: open ? TextOverflow.visible : TextOverflow.ellipsis,
              style: theme.textTheme.p,
            ),
          ],
          if (open) ...[
            const SizedBox(height: 12),
            for (final scene in scenes)
              _SceneRow(novelId: novelId, scene: scene, canEdit: canEdit),
            const SizedBox(height: 8),
            Row(
              children: [
                if (canEdit)
                  ShadButton.outline(
                    size: ShadButtonSize.sm,
                    onPressed: () => showChapterDialog(
                      context,
                      novelId: novelId,
                      chapter: chapter,
                    ),
                    child: Text(l10n.editChapter),
                  ),
                const SizedBox(width: 8),
                if (canEdit && isLast)
                  ShadButton.outline(
                    size: ShadButtonSize.sm,
                    onPressed: () => showSceneDialog(
                      context,
                      novelId: novelId,
                      chapterId: chapter.id,
                    ),
                    child: Text(l10n.addScene),
                  ),
              ],
            ),
            if (canEdit && !isLast) ...[
              const SizedBox(height: 6),
              Text(l10n.addSceneNote, style: theme.textTheme.muted),
            ],
          ],
        ],
      ),
    );
  }
}

class _SceneRow extends ConsumerWidget {
  const _SceneRow({
    required this.novelId,
    required this.scene,
    required this.canEdit,
  });

  final String novelId;
  final SceneSummary scene;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final written = scene.revisionId != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: theme.colorScheme.border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        l10n.sceneLabel(scene.ordinal),
                        style: theme.textTheme.small,
                      ),
                      const SizedBox(width: 8),
                      written
                          ? ShadBadge.secondary(child: Text(l10n.sceneWritten))
                          : ShadBadge.outline(
                              child: Text(l10n.sceneNotWritten),
                            ),
                      if (scene.stale == true) ...[
                        const SizedBox(width: 6),
                        ShadBadge.destructive(child: Text(l10n.sceneStale)),
                      ],
                      if (scene.heat != null &&
                          ref.watch(adultAvailableProvider)) ...[
                        const SizedBox(width: 6),
                        ShadBadge.outline(
                          child: Text(
                            '${l10n.heatLabel} ${l10n.heatLevel(scene.heat!)}',
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (scene.brief.trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(scene.brief, style: theme.textTheme.muted),
                  ],
                ],
              ),
            ),
            if (written)
              ShadButton.ghost(
                size: ShadButtonSize.sm,
                onPressed: () =>
                    context.go('/novels/$novelId/read?scene=${scene.id}'),
                child: Text(l10n.read),
              ),
            if (canEdit)
              ShadButton.ghost(
                size: ShadButtonSize.sm,
                onPressed: () => showSceneDialog(
                  context,
                  novelId: novelId,
                  chapterId: scene.chapterId,
                  scene: scene,
                ),
                child: Text(l10n.editScene),
              ),
          ],
        ),
      ),
    );
  }
}

/// Turns what a failed structure change means into words.
String structureErrorText(BuildContext context, AppError error) {
  final l10n = context.l10n;
  if (error.code == 'novel.has_active_jobs') return l10n.outlineBusy;
  if (error.kind == AppErrorKind.stale) return l10n.changedElsewhere;
  return errorText(l10n, error);
}

/// After a change the outline and the dashboard numbers are stale.
void refreshOutline(WidgetRef ref, String novelId) {
  ref.invalidate(outlineProvider(novelId));
  ref.invalidate(novelStatsProvider(novelId));
}
