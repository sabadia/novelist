import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show SelectableText;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/core/branch.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/design/typography.dart';
import 'package:novelist_app/features/manuscript/manuscript_repository.dart';
import 'package:novelist_app/features/manuscript/reader_settings.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// A scene's current prose, read once per scene and branch.
final sceneTextProvider =
    FutureProvider.family<RevisionView?, ({String novelId, String sceneId})>((
      ref,
      key,
    ) async {
      final repo = ref.watch(manuscriptRepositoryProvider);
      ref.watch(selectedBranchesProvider);
      if (repo == null) throw StateError('not signed in');
      try {
        return await repo.text(key.novelId, key.sceneId);
      } on AppError catch (error) {
        if (error.kind == AppErrorKind.notFound) return null; // not written yet
        rethrow;
      }
    });

/// Reads a novel one chapter at a time, in a serif at the size the reader chose.
class ReaderPage extends ConsumerStatefulWidget {
  const ReaderPage({super.key, required this.novelId, this.sceneId});

  final String novelId;

  /// A scene to open at; its chapter is shown.
  final String? sceneId;

  @override
  ConsumerState<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends ConsumerState<ReaderPage> {
  int? _chapter;

  int _initialChapter(Outline outline) {
    final scene = widget.sceneId;
    if (scene != null) {
      for (var i = 0; i < outline.chapters.length; i++) {
        if (outline.chapters[i].scenes.any((s) => s.id == scene)) return i;
      }
    }
    for (var i = 0; i < outline.chapters.length; i++) {
      if (outline.chapters[i].scenes.any((s) => s.revisionId != null)) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final outline = ref.watch(outlineProvider(widget.novelId));
    return AsyncView<Outline>(
      value: outline,
      onRetry: () => ref.invalidate(outlineProvider(widget.novelId)),
      isEmpty: (o) =>
          !o.chapters.any((c) => c.scenes.any((s) => s.revisionId != null)),
      empty: EmptyState(message: l10n.readEmpty),
      data: (context, data) {
        final index = (_chapter ?? _initialChapter(data)).clamp(
          0,
          data.chapters.length - 1,
        );
        return _Chapter(
          novelId: widget.novelId,
          outline: data,
          index: index,
          focusScene: widget.sceneId,
          onSelect: (i) => setState(() => _chapter = i),
        );
      },
    );
  }
}

class _Chapter extends ConsumerWidget {
  const _Chapter({
    required this.novelId,
    required this.outline,
    required this.index,
    required this.focusScene,
    required this.onSelect,
  });

  final String novelId;
  final Outline outline;
  final int index;
  final String? focusScene;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final settings = ref.watch(readerSettingsProvider);
    final chapters = outline.chapters.toList();
    final chapter = chapters[index];
    final title = chapter.title.trim().isEmpty
        ? l10n.chapterLabel(chapter.ordinal)
        : '${l10n.chapterLabel(chapter.ordinal)}: ${chapter.title}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 8),
          child: LayoutBuilder(
            builder: (context, room) => Row(
              children: [
                ShadIconButton.outline(
                  onPressed: index > 0 ? () => onSelect(index - 1) : null,
                  icon: Icon(
                    LucideIcons.chevronLeft,
                    size: 16,
                    semanticLabel: context.l10n.readerPrevChapter,
                  ),
                ),
                const SizedBox(width: 8),
                ShadIconButton.outline(
                  onPressed: index < chapters.length - 1
                      ? () => onSelect(index + 1)
                      : null,
                  icon: Icon(
                    LucideIcons.chevronRight,
                    size: 16,
                    semanticLabel: context.l10n.readerNextChapter,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.large,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                // A column width can only change anything where there is more
                // room than the narrowest one.
                _ReaderControls(
                  widths: room.maxWidth > ReadingWidth.narrow.maxWidth,
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: settings.width.maxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < chapter.scenes.length; i++) ...[
                      if (i > 0)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: Text('⁂', style: theme.textTheme.muted),
                          ),
                        ),
                      _SceneText(
                        key: ValueKey('scene-${chapter.scenes[i].id}'),
                        novelId: novelId,
                        scene: chapter.scenes[i],
                        settings: settings,
                        focus: chapter.scenes[i].id == focusScene,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SceneText extends ConsumerWidget {
  const _SceneText({
    super.key,
    required this.novelId,
    required this.scene,
    required this.settings,
    required this.focus,
  });

  final String novelId;
  final SceneSummary scene;
  final ReaderSettings settings;
  final bool focus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final color = theme.colorScheme.foreground;
    if (scene.revisionId == null) {
      return Text(l10n.readSceneNotWritten, style: theme.textTheme.muted);
    }
    final key = (novelId: novelId, sceneId: scene.id);
    final text = ref.watch(sceneTextProvider(key));
    final style = proseStyle(fontSize: settings.fontSize, color: color);
    return AsyncView<RevisionView?>(
      value: text,
      onRetry: () => ref.invalidate(sceneTextProvider(key)),
      skeleton: const SkeletonList(rows: 3, compact: true),
      isEmpty: (revision) => revision == null,
      empty: Text(l10n.readSceneNotWritten, style: theme.textTheme.muted),
      data: (context, revision) {
        final paragraphs = splitParagraphs(revision!.text);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final paragraph in paragraphs)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: SelectableText(paragraph, style: style),
              ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                l10n.words(revision.words),
                style: theme.textTheme.muted,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Prose as paragraphs: blank lines separate them, and a single line break
/// inside one is kept as a space-free break by the text itself.
List<String> splitParagraphs(String text) => [
  for (final part in text.split(RegExp(r'\n\s*\n')))
    if (part.trim().isNotEmpty) part.trim(),
];

class _ReaderControls extends ConsumerWidget {
  const _ReaderControls({required this.widths});

  /// Whether to offer the column widths as well as the text size.
  final bool widths;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(readerSettingsProvider);
    final notifier = ref.read(readerSettingsProvider.notifier);
    return Row(
      children: [
        ShadIconButton.ghost(
          onPressed: settings.fontSize > ReaderSettings.minSize
              ? () => notifier.setFontSize(settings.fontSize - 2)
              : null,
          icon: Icon(
            LucideIcons.minus,
            size: 16,
            semanticLabel: l10n.readerTextSmaller,
          ),
        ),
        ShadIconButton.ghost(
          onPressed: settings.fontSize < ReaderSettings.maxSize
              ? () => notifier.setFontSize(settings.fontSize + 2)
              : null,
          icon: Icon(
            LucideIcons.plus,
            size: 16,
            semanticLabel: l10n.readerTextLarger,
          ),
        ),
        for (final entry in {
          if (widths) ...{
            ReadingWidth.narrow: l10n.readNarrow,
            ReadingWidth.medium: l10n.readMedium,
            ReadingWidth.wide: l10n.readWide,
          },
        }.entries)
          (entry.key == settings.width
              ? ShadButton.secondary
              : ShadButton.ghost)(
            size: ShadButtonSize.sm,
            onPressed: () => notifier.setWidth(entry.key),
            child: Text(entry.value),
          ),
      ],
    );
  }
}
