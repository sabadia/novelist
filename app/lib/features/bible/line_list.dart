import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/features/bible/bible_repository.dart';
import 'package:novelist_app/features/jobs/start_widgets.dart';
import 'package:novelist_app/features/novels/novels_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The world rules or the story arcs: a list of lines saved as a whole.
class LineList extends ConsumerWidget {
  const LineList({
    super.key,
    required this.novelId,
    required this.which,
    required this.canEdit,
  });

  final String novelId;
  final BibleList which;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = (novelId: novelId, which: which);
    return AsyncView<ItemsView>(
      value: ref.watch(bibleListProvider(key)),
      onRetry: () => ref.invalidate(bibleListProvider(key)),
      isEmpty: (_) => false,
      data: (context, list) => _Editor(
        key: ValueKey('${which.name}-${list.version}'),
        novelId: novelId,
        which: which,
        canEdit: canEdit,
        list: list,
      ),
    );
  }
}

class _Editor extends ConsumerStatefulWidget {
  const _Editor({
    super.key,
    required this.novelId,
    required this.which,
    required this.canEdit,
    required this.list,
  });

  final String novelId;
  final BibleList which;
  final bool canEdit;
  final ItemsView list;

  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  late final List<TextEditingController> _lines = [
    for (final line in widget.list.items) TextEditingController(text: line),
  ];
  bool _busy = false;
  bool _tried = false;
  AppError? _error;

  @override
  void dispose() {
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  String? _problem(AppLocalizations l10n, String text) {
    final max = ref.read(limitsProvider)['rule'];
    if (text.trim().isEmpty) return l10n.listEmptyLine;
    final length = text.runes.length;
    return length > max ? l10n.fieldTooLong(max, length) : null;
  }

  Future<void> _save() async {
    setState(() {
      _tried = true;
      _error = null;
    });
    final l10n = context.l10n;
    if (_lines.any((line) => _problem(l10n, line.text) != null)) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(bibleRepositoryProvider)!
          .saveList(
            widget.novelId,
            widget.which,
            version: widget.list.version,
            items: [for (final line in _lines) line.text.trim()],
          );
      _reload();
    } on AppError catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The lists share the novel's version, so all of them are read again.
  void _reload() {
    for (final which in BibleList.values) {
      ref.invalidate(
        bibleListProvider((novelId: widget.novelId, which: which)),
      );
    }
    ref.invalidate(novelProvider(widget.novelId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final max = ref.watch(
      limitsProvider,
    )[widget.which == BibleList.rules ? 'rules_per_novel' : 'arcs_per_novel'];
    final stale = _error?.kind == AppErrorKind.stale;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.which == BibleList.rules ? l10n.rulesHint : l10n.arcsHint,
            style: theme.textTheme.muted,
          ),
          const SizedBox(height: 12),
          if (_lines.isEmpty)
            Text(l10n.bibleEmpty, style: theme.textTheme.muted),
          for (final (index, line) in _lines.indexed)
            Padding(
              key: ObjectKey(line),
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ShadInput(
                          controller: line,
                          readOnly: !widget.canEdit,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      if (widget.canEdit) ...[
                        const SizedBox(width: 8),
                        ShadButton.ghost(
                          size: ShadButtonSize.sm,
                          onPressed: () => setState(() {
                            _lines.removeAt(index).dispose();
                          }),
                          child: Text(l10n.listRemoveLine),
                        ),
                      ],
                    ],
                  ),
                  if (_problem(l10n, line.text) case final problem?
                      when _tried || line.text.trim().isNotEmpty)
                    ProblemLine(problem),
                ],
              ),
            ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            ShadAlert.destructive(
              description: Text(
                stale ? l10n.changedElsewhere : errorText(l10n, _error!),
              ),
            ),
            if (stale) ...[
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ShadButton.outline(
                  size: ShadButtonSize.sm,
                  onPressed: _reload,
                  child: Text(l10n.retry),
                ),
              ),
            ],
          ],
          if (widget.canEdit) ...[
            const SizedBox(height: 8),
            if (_lines.length >= max)
              Text(l10n.listFull(max), style: theme.textTheme.muted),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ShadButton.outline(
                  onPressed: _lines.length >= max
                      ? null
                      : () =>
                            setState(() => _lines.add(TextEditingController())),
                  child: Text(l10n.listAddLine),
                ),
                ShadButton(
                  onPressed: _busy ? null : _save,
                  child: Text(_busy ? l10n.saving : l10n.saveChanges),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
