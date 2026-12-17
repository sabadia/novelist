import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/features/admin/entry_editor.dart';
import 'package:novelist_app/features/admin/models_draft.dart';
import 'package:novelist_app/features/admin/models_repository.dart';
import 'package:novelist_app/features/admin/providers_repository.dart';
import 'package:novelist_app/features/jobs/start_widgets.dart' show ProblemLine;
import 'package:novelist_app/features/novels/novels_repository.dart';
import 'package:novelist_app/features/spend/spend_page.dart' show tierName;
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// One thing the server's check found, from a check or from a refused save.
class Finding {
  const Finding(this.code, this.severity, this.path, this.message);

  factory Finding.fromIssue(IssueView i) =>
      Finding(i.code, i.severity.name, i.path, i.message);

  final String code;

  /// `error`, `warning` or `info`.
  final String severity;
  final String path;
  final String message;
}

/// The findings a refused save carries in its problem document.
List<Finding> findingsOf(AppError error) {
  final issues = error.extra['issues'];
  if (issues is! List) return const [];
  return [
    for (final i in issues)
      if (i is Map)
        Finding(
          '${i['code']}',
          '${i['severity']}',
          '${i['path']}',
          '${i['message']}',
        ),
  ];
}

/// The tiers, embedding and classifier an owner sets up, with the server's
/// own check beside them.
class ModelsPage extends ConsumerWidget {
  const ModelsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providers = ref.watch(providersProvider);
    return AsyncView<ModelsConfigView>(
      value: ref.watch(modelsConfigProvider),
      onRetry: () {
        ref.invalidate(modelsConfigProvider);
        ref.invalidate(providersProvider);
      },
      skeleton: const SkeletonList(rows: 4, compact: true),
      data: (context, view) => _ModelsEditor(
        // A new version is a new editor: the draft starts again from it.
        key: ValueKey('${view.version}-${view.source_.name}'),
        view: view,
        providers: providers.value ?? const [],
      ),
    );
  }
}

class _ModelsEditor extends ConsumerStatefulWidget {
  const _ModelsEditor({super.key, required this.view, required this.providers});

  final ModelsConfigView view;
  final List<ProviderView> providers;

  @override
  ConsumerState<_ModelsEditor> createState() => _ModelsEditorState();
}

class _ModelsEditorState extends ConsumerState<_ModelsEditor> {
  late ModelsDraft _draft = ModelsDraft.from(widget.view.models);
  late String _clean = _signature(_draft);
  List<Finding>? _findings;
  bool _tried = false;
  bool _busy = false;
  AppError? _error;
  String? _notice;

  /// What the draft says, as text, to tell whether it differs from the saved.
  static String _signature(ModelsDraft d) {
    String entry(EntryDraft e) => [
      e.providerId,
      e.model,
      e.priceRef,
      e.rateIn,
      e.rateOut,
      e.batch,
      e.reasoning,
      e.uncensored,
      e.prompted,
    ].join('|');
    return [
      for (final t in tierOrder) '$t:${d.tiers[t]!.map(entry).join(';')}',
      if (d.embedding != null)
        'emb:${d.embedding!.providerId}|${d.embedding!.model}|${d.embedding!.dimension}|${d.embedding!.uncensored}',
      if (d.classifier != null) 'cls:${entry(d.classifier!)}',
    ].join('\n');
  }

  bool get _dirty => _signature(_draft) != _clean;

  bool get _adultOn =>
      ref.read(serverInfoProvider).value?.features['adult_content'] == true;

  void _edited() => setState(() {
    _notice = null;
    _findings = null;
  });

  Future<void> _work(Future<void> Function() job) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await job();
    } on AppError catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        final refused = findingsOf(error);
        if (refused.isNotEmpty) _findings = refused;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// False, and shows what is wrong, while a field is in a form the server
  /// would refuse outright.
  bool _formsOk() {
    setState(() => _tried = true);
    return !_draft.hasProblems;
  }

  Future<void> _check() async {
    if (!_formsOk()) return;
    await _work(() async {
      final found = await ref
          .read(modelsRepositoryProvider)!
          .check(_draft.toConfig());
      if (mounted) {
        setState(() {
          _findings = [for (final i in found) Finding.fromIssue(i)];
          _notice = null;
        });
      }
    });
  }

  Future<void> _save() async {
    if (!_formsOk()) return;
    await _work(() async {
      final repo = ref.read(modelsRepositoryProvider)!;
      await repo.save(_draft.toConfig(), widget.view.version);
      ref.invalidate(modelsConfigProvider);
      ref.invalidate(serverInfoProvider);
      if (mounted) setState(() => _notice = context.l10n.modelsSaved);
    });
  }

  Future<void> _useFile() async {
    final l10n = context.l10n;
    final sure = await showShadDialog<bool>(
      context: context,
      builder: (context) => ShadDialog.alert(
        title: Text(l10n.modelsUseFile),
        description: Text(l10n.modelsUseFileConfirm),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          ShadButton.destructive(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.modelsUseFile),
          ),
        ],
      ),
    );
    if (sure != true) return;
    await _work(() async {
      await ref.read(modelsRepositoryProvider)!.forgetSaved();
      ref.invalidate(modelsConfigProvider);
      ref.invalidate(serverInfoProvider);
    });
  }

  Future<void> _import() async {
    await _work(() async {
      final done = await ref.read(modelsRepositoryProvider)!.importFile();
      ref.invalidate(modelsConfigProvider);
      ref.invalidate(providersProvider);
      ref.invalidate(serverInfoProvider);
      if (mounted) {
        setState(() {
          _notice = [
            context.l10n.modelsImported(
              done.connectionsCreated,
              done.connectionsReused,
              done.keysStored,
            ),
            ...done.notes,
          ].join('\n');
        });
      }
    });
  }

  void _discard() => setState(() {
    _draft = ModelsDraft.from(widget.view.models);
    _clean = _signature(_draft);
    _findings = null;
    _notice = null;
    _error = null;
    _tried = false;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final source = widget.view.source_;
    final blocked = _findings?.any((f) => f.severity == 'error') ?? false;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.modelsHint, style: theme.textTheme.muted),
          const SizedBox(height: 8),
          ShadAlert(
            description: Text(
              source == ModelsConfigViewSource_Enum.database
                  ? l10n.modelsSourceDatabase
                  : source == ModelsConfigViewSource_Enum.file
                  ? l10n.modelsSourceFile
                  : l10n.modelsSourceNone,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ShadButton(
                onPressed: _busy || blocked ? null : _save,
                child: Text(l10n.modelsSave),
              ),
              ShadButton.outline(
                onPressed: _busy ? null : _check,
                child: Text(l10n.modelsCheck),
              ),
              if (_dirty)
                ShadButton.ghost(
                  onPressed: _busy ? null : _discard,
                  child: Text(l10n.modelsDiscard),
                ),
              if (source == ModelsConfigViewSource_Enum.file)
                ShadButton.outline(
                  onPressed: _busy ? null : _import,
                  child: Text(l10n.modelsImport),
                ),
              if (source == ModelsConfigViewSource_Enum.database)
                ShadButton.ghost(
                  onPressed: _busy ? null : _useFile,
                  child: Text(l10n.modelsUseFile),
                ),
              if (_dirty) ShadBadge.outline(child: Text(l10n.modelsUnsaved)),
            ],
          ),
          if (blocked) ProblemLine(l10n.findingsBlocked),
          if (_notice != null) ...[
            const SizedBox(height: 12),
            ShadAlert(description: Text(_notice!)),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            ShadAlert.destructive(description: Text(errorText(l10n, _error!))),
          ],
          if (_findings != null) ...[
            const SizedBox(height: 12),
            FindingsPanel(findings: _findings!),
          ],
          const SizedBox(height: 16),
          for (final tier in tierOrder)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _TierCard(
                tier: tier,
                chain: _draft.tiers[tier]!,
                providers: widget.providers,
                showProblems: _tried,
                showUncensored: _adultOn,
                onChanged: _edited,
              ),
            ),
          _SimpleCard(
            title: l10n.embeddingTitle,
            hint: l10n.embeddingHint,
            child: _draft.embedding == null
                ? Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ShadButton.outline(
                      size: ShadButtonSize.sm,
                      onPressed: () {
                        _draft.embedding = EmbeddingDraft();
                        _edited();
                      },
                      child: Text(l10n.embeddingAdd),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      EmbeddingEditor(
                        entry: _draft.embedding!,
                        providers: widget.providers,
                        showProblems: _tried,
                        showUncensored:
                            _adultOn || _draft.embedding!.uncensored,
                        onChanged: _edited,
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: ShadButton.ghost(
                          size: ShadButtonSize.sm,
                          onPressed: () {
                            _draft.embedding = null;
                            _edited();
                          },
                          child: Text(l10n.embeddingRemove),
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 12),
          _SimpleCard(
            title: l10n.classifierTitle,
            hint: l10n.classifierHint,
            child: _draft.classifier == null
                ? Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ShadButton.outline(
                      size: ShadButtonSize.sm,
                      onPressed: () {
                        _draft.classifier = EntryDraft(uncensored: true);
                        _edited();
                      },
                      child: Text(l10n.classifierAdd),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      EntryEditor(
                        key: ValueKey(_draft.classifier!.uid),
                        entry: _draft.classifier!,
                        providers: widget.providers,
                        showProblems: _tried,
                        showUncensored: false,
                        onChanged: _edited,
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: ShadButton.ghost(
                          size: ShadButtonSize.sm,
                          onPressed: () {
                            _draft.classifier = null;
                            _edited();
                          },
                          child: Text(l10n.entryRemove),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _SimpleCard extends StatelessWidget {
  const _SimpleCard({
    required this.title,
    required this.hint,
    required this.child,
  });

  final String title;
  final String hint;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return ShadCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: theme.textTheme.large),
          const SizedBox(height: 4),
          Text(hint, style: theme.textTheme.muted),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _TierCard extends StatelessWidget {
  const _TierCard({
    required this.tier,
    required this.chain,
    required this.providers,
    required this.showProblems,
    required this.showUncensored,
    required this.onChanged,
  });

  final String tier;
  final List<EntryDraft> chain;
  final List<ProviderView> providers;
  final bool showProblems;
  final bool showUncensored;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    void move(int from, int to) {
      final entry = chain.removeAt(from);
      chain.insert(to, entry);
      onChanged();
    }

    return ShadCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tierName(l10n, tier), style: theme.textTheme.large),
          const SizedBox(height: 8),
          if (chain.isEmpty) Text(l10n.tierEmpty, style: theme.textTheme.muted),
          for (var i = 0; i < chain.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: theme.colorScheme.border),
                  borderRadius: theme.radius,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          ShadBadge.secondary(
                            child: Text(
                              i == 0 ? l10n.entryFirst : l10n.entryFallback(i),
                            ),
                          ),
                          if (i > 0)
                            ShadButton.ghost(
                              size: ShadButtonSize.sm,
                              onPressed: () => move(i, i - 1),
                              child: Text(l10n.entryUp),
                            ),
                          if (i < chain.length - 1)
                            ShadButton.ghost(
                              size: ShadButtonSize.sm,
                              onPressed: () => move(i, i + 1),
                              child: Text(l10n.entryDown),
                            ),
                          ShadButton.ghost(
                            size: ShadButtonSize.sm,
                            onPressed: () {
                              chain.removeAt(i);
                              onChanged();
                            },
                            child: Text(l10n.entryRemove),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      EntryEditor(
                        key: ValueKey(chain[i].uid),
                        entry: chain[i],
                        providers: providers,
                        showProblems: showProblems,
                        showUncensored: showUncensored || chain[i].uncensored,
                        onChanged: onChanged,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ShadButton.outline(
              size: ShadButtonSize.sm,
              onPressed: () {
                chain.add(EntryDraft());
                onChanged();
              },
              child: Text(l10n.entryAdd),
            ),
          ),
        ],
      ),
    );
  }
}

class FindingsPanel extends StatelessWidget {
  const FindingsPanel({super.key, required this.findings});

  final List<Finding> findings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    return ShadCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.findingsTitle, style: theme.textTheme.large),
          const SizedBox(height: 8),
          if (findings.isEmpty)
            Text(l10n.findingsNone, style: theme.textTheme.muted),
          for (final f in findings)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  switch (f.severity) {
                    'error' => ShadBadge.destructive(
                      child: Text(l10n.sevError),
                    ),
                    'warning' => ShadBadge.secondary(
                      child: Text(l10n.sevWarning),
                    ),
                    _ => ShadBadge.outline(child: Text(l10n.sevInfo)),
                  },
                  Text(f.path, style: theme.textTheme.small),
                  Text(f.message, style: theme.textTheme.muted),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
