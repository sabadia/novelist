import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/core/branch.dart';
import 'package:novelist_app/features/bible/bible_page.dart';
import 'package:novelist_app/features/branches/branches_page.dart';
import 'package:novelist_app/features/exports/exports_page.dart';
import 'package:novelist_app/features/canon/canon_page.dart';
import 'package:novelist_app/features/jobs/generate_page.dart';
import 'package:novelist_app/features/jobs/jobs_section.dart';
import 'package:novelist_app/features/jobs/setup_page.dart';
import 'package:novelist_app/features/manuscript/outline_page.dart';
import 'package:novelist_app/features/manuscript/reader_page.dart';
import 'package:novelist_app/features/manuscript/write_page.dart';
import 'package:novelist_app/features/adult/adult.dart';
import 'package:novelist_app/features/adult/adult_widgets.dart';
import 'package:novelist_app/features/adult/content_draft.dart';
import 'package:novelist_app/features/novels/novel_draft.dart';
import 'package:novelist_app/features/novels/novel_form.dart';
import 'package:novelist_app/features/novels/novel_overview.dart';
import 'package:novelist_app/features/novels/novels_repository.dart';
import 'package:novelist_app/features/review/review_page.dart';
import 'package:novelist_app/features/spend/spend_page.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// One novel: its dashboard and its brief, and a way to delete it.
class NovelPage extends ConsumerStatefulWidget {
  const NovelPage({
    super.key,
    required this.novelId,
    this.section = 'overview',
    this.sceneId,
    this.jobId,
  });

  final String novelId;

  /// A scene to open the reader at.
  final String? sceneId;

  /// A job to show in the Jobs section; the newest one if null.
  final String? jobId;

  /// Which part of the novel is open: `overview`, `brief`, and the sections
  /// later milestones add.
  final String section;

  @override
  ConsumerState<NovelPage> createState() => _NovelPageState();
}

class _NovelPageState extends ConsumerState<NovelPage> {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final novel = ref.watch(novelProvider(widget.novelId));
    final session = ref.watch(sessionProvider).value;
    final identity = session is SignedIn ? session.identity : null;
    final canEdit =
        identity?.can(Role.editor, novelId: widget.novelId) ?? false;
    final canDelete =
        identity?.can(Role.owner, novelId: widget.novelId) ?? false;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: AsyncView<NovelView>(
        value: novel,
        onRetry: () => ref.invalidate(novelProvider(widget.novelId)),
        isEmpty: (_) => false,
        data: (context, loaded) {
          // An explicit novel stays closed until this device has said, once,
          // that the person is an adult.
          final gated =
              isExplicit(loaded) && !ref.watch(adultPrefsProvider).confirmed;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ShadButton.link(
                  padding: EdgeInsets.zero,
                  onPressed: () => context.go('/'),
                  child: Text(l10n.backToNovels),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      loaded.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.h2,
                    ),
                  ),
                  if (isExplicit(loaded)) ...[
                    const AdultBadge(),
                    const SizedBox(width: 8),
                  ],
                  if (canDelete)
                    ShadButton.destructive(
                      size: ShadButtonSize.sm,
                      onPressed: () => _confirmDelete(context, loaded),
                      child: Text(l10n.deleteNovel),
                    ),
                ],
              ),
              if (ref.watch(selectedBranchesProvider)[widget.novelId]
                  case final branch?) ...[
                const SizedBox(height: 8),
                ShadAlert(
                  description: Wrap(
                    spacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(l10n.branchOn(branch)),
                      ShadButton.outline(
                        size: ShadButtonSize.sm,
                        onPressed: () => ref
                            .read(selectedBranchesProvider.notifier)
                            .select(widget.novelId, null),
                        child: Text(l10n.branchBack),
                      ),
                    ],
                  ),
                ),
              ],
              if (!gated) ...[
                const SizedBox(height: 12),
                _SectionBar(
                  sections: [
                    ('overview', l10n.tabOverview),
                    ('outline', l10n.tabOutline),
                    ('bible', l10n.tabBible),
                    ('canon', l10n.tabCanon),
                    ('read', l10n.tabRead),
                    ('write', l10n.tabWrite),
                    ('jobs', l10n.tabJobs),
                    ('review', l10n.tabReview),
                    ('branches', l10n.tabBranches),
                    ('exports', l10n.tabExports),
                    ('brief', l10n.tabBrief),
                    if (canEdit) ('spend', l10n.tabSpend),
                  ],
                  current: widget.section,
                  onSelect: (id) => context.go('/novels/${widget.novelId}/$id'),
                ),
              ],
              const SizedBox(height: 4),
              Expanded(
                child: gated
                    ? const SingleChildScrollView(child: AdultGate())
                    : switch (widget.section) {
                        'brief' => SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (!canEdit) ...[
                                ShadAlert(
                                  description: Text(l10n.readOnlyNovel),
                                ),
                                const SizedBox(height: 16),
                              ],
                              NovelForm(
                                key: ValueKey('brief-${loaded.version}'),
                                initial: NovelDraft(
                                  title: loaded.title,
                                  language: loaded.language.name,
                                  premise: loaded.premise,
                                  styleGuide: loaded.styleGuide,
                                  content: ContentDraft.from(loaded.content),
                                ),
                                showContent: ref.watch(adultAvailableProvider),
                                readOnly: !canEdit,
                                submitLabel: l10n.saveChanges,
                                busyLabel: l10n.saving,
                                onSubmit: (draft) async {
                                  final repo = ref.read(
                                    novelsRepositoryProvider,
                                  )!;
                                  await repo.updateBrief(
                                    widget.novelId,
                                    version: loaded.version,
                                    title: draft.title,
                                    premise: draft.premise,
                                    styleGuide: draft.styleGuide,
                                    // Sent only when changed: the server locks the
                                    // genre and rating once a bible exists.
                                    content:
                                        draft.content == null ||
                                            draft.content!.sameAs(
                                              ContentDraft.from(loaded.content),
                                            )
                                        ? null
                                        : draft.content!.toProfile(
                                            language: loaded.language.name,
                                          ),
                                  );
                                  ref.invalidate(novelProvider(widget.novelId));
                                  ref.invalidate(novelsProvider);
                                },
                              ),
                            ],
                          ),
                        ),
                        'outline' => OutlinePage(novelId: widget.novelId),
                        'jobs' => JobsSection(
                          novelId: widget.novelId,
                          jobId: widget.jobId,
                        ),
                        'setup' => SetupPage(
                          novelId: widget.novelId,
                          initialBrief: loaded.premise,
                        ),
                        'generate' => GeneratePage(novelId: widget.novelId),
                        'spend' => SpendPage(novelId: widget.novelId),
                        'bible' => BiblePage(novelId: widget.novelId),
                        'canon' => CanonPage(novelId: widget.novelId),
                        'review' => ReviewPage(novelId: widget.novelId),
                        'branches' => BranchesPage(novelId: widget.novelId),
                        'exports' => ExportsPage(novelId: widget.novelId),
                        'write' => WritePage(
                          novelId: widget.novelId,
                          sceneId: widget.sceneId,
                        ),
                        'read' => ReaderPage(
                          novelId: widget.novelId,
                          sceneId: widget.sceneId,
                        ),
                        _ => NovelOverview(novelId: widget.novelId),
                      },
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, NovelView novel) {
    return showShadDialog<void>(
      context: context,
      builder: (_) => _DeleteDialog(novel: novel),
    );
  }
}

class _DeleteDialog extends ConsumerStatefulWidget {
  const _DeleteDialog({required this.novel});

  final NovelView novel;

  @override
  ConsumerState<_DeleteDialog> createState() => _DeleteDialogState();
}

class _DeleteDialogState extends ConsumerState<_DeleteDialog> {
  final _typed = TextEditingController();
  bool _busy = false;
  AppError? _error;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(novelsRepositoryProvider)!.delete(widget.novel.id);
      ref.invalidate(novelsProvider);
      if (mounted) {
        Navigator.of(context).pop();
        context.go('/');
      }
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
    final matches = _typed.text.trim() == widget.novel.title.trim();
    return ShadDialog.alert(
      title: Text(l10n.deleteTitle(widget.novel.title)),
      description: Text(l10n.deleteBody),
      actions: [
        ShadButton.outline(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        ShadButton.destructive(
          onPressed: matches && !_busy ? _delete : null,
          child: Text(_busy ? l10n.deleting : l10n.deleteConfirmButton),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.deleteTypeToConfirm, style: theme.textTheme.small),
            const SizedBox(height: 6),
            ShadInput(controller: _typed, onChanged: (_) => setState(() {})),
            if (_error != null) ...[
              const SizedBox(height: 12),
              ShadAlert.destructive(
                description: Text(errorText(l10n, _error!)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The parts of a novel, as a row that scrolls sideways when it is too wide,
/// keeping the open part in view.
class _SectionBar extends StatefulWidget {
  const _SectionBar({
    required this.sections,
    required this.current,
    required this.onSelect,
  });

  final List<(String, String)> sections;
  final String current;
  final ValueChanged<String> onSelect;

  @override
  State<_SectionBar> createState() => _SectionBarState();
}

class _SectionBarState extends State<_SectionBar> {
  final _current = GlobalKey();

  @override
  void initState() {
    super.initState();
    _reveal();
  }

  @override
  void didUpdateWidget(_SectionBar old) {
    super.didUpdateWidget(old);
    if (old.current != widget.current) _reveal();
  }

  void _reveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chip = _current.currentContext;
      if (chip != null) Scrollable.ensureVisible(chip, alignment: 0.5);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (id, label) in widget.sections)
            Padding(
              key: id == widget.current ? _current : null,
              padding: const EdgeInsetsDirectional.only(end: 8),
              child:
                  (id == widget.current
                  ? ShadButton.secondary
                  : ShadButton.ghost)(
                    size: ShadButtonSize.sm,
                    onPressed: () => widget.onSelect(id),
                    child: Text(label),
                  ),
            ),
        ],
      ),
    );
  }
}
