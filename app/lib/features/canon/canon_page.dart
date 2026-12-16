import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/bible/bible_repository.dart';
import 'package:novelist_app/features/canon/canon_dialogs.dart';
import 'package:novelist_app/features/canon/canon_repository.dart';
import 'package:novelist_app/features/canon/canon_text.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Everything the story has established, searchable, with where it came from.
class CanonPage extends ConsumerStatefulWidget {
  const CanonPage({super.key, required this.novelId});

  final String novelId;

  @override
  ConsumerState<CanonPage> createState() => _CanonPageState();
}

const _any = '';

class _CanonPageState extends ConsumerState<CanonPage> {
  final _text = TextEditingController();
  final _asOf = TextEditingController();
  String _subject = _any;
  String _kind = _any;
  String _status = _any;
  String _origin = _any;

  /// What was last searched for. Typing does not search until asked.
  CanonFilter _filter = const CanonFilter();

  @override
  void dispose() {
    _text.dispose();
    _asOf.dispose();
    super.dispose();
  }

  void _search() {
    final scene = int.tryParse(_asOf.text.trim());
    setState(() {
      _filter = CanonFilter(
        text: _text.text.trim(),
        subject: _subject == _any ? null : _subject,
        kind: _kind == _any ? null : AssertionKind.valueOf(_kind),
        status: _status == _any ? null : AssertionStatus.valueOf(_status),
        origin: _origin == _any ? null : Origin.valueOf(_origin),
        asOf: scene != null && scene >= 0 ? scene : null,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final session = ref.watch(sessionProvider).value;
    final canEdit =
        session is SignedIn &&
        session.identity.can(Role.editor, novelId: widget.novelId);
    final entities =
        ref.watch(entitiesProvider(widget.novelId)).value ??
        const <EntityView>[];
    final names = {for (final e in entities) e.id: e.name};
    final query = (novelId: widget.novelId, filter: _filter);
    final results = ref.watch(canonSearchProvider(query));

    Widget choice(
      String label,
      String value,
      Map<String, String> options,
      ValueChanged<String> onChanged,
    ) => SizedBox(
      width: 190,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: theme.textTheme.small),
          const SizedBox(height: 4),
          ShadSelect<String>(
            key: ValueKey('filter-$label'),
            minWidth: 190,
            initialValue: value,
            onChanged: (v) {
              onChanged(v ?? _any);
              _search();
            },
            selectedOptionBuilder: (context, v) => Text(
              options[v] ?? l10n.canonAny,
              overflow: TextOverflow.ellipsis,
            ),
            options: [
              ShadOption(value: _any, child: Text(l10n.canonAny)),
              for (final option in options.entries)
                ShadOption(value: option.key, child: Text(option.value)),
            ],
          ),
        ],
      ),
    );

    final header = <Widget>[
      const SizedBox(height: 12),
      Text(l10n.canonHint, style: theme.textTheme.muted),
      const SizedBox(height: 12),
      Text(l10n.canonSearchLabel, style: theme.textTheme.small),
      const SizedBox(height: 4),
      Row(
        children: [
          Expanded(
            child: ShadInput(controller: _text, onSubmitted: (_) => _search()),
          ),
          const SizedBox(width: 8),
          ShadButton(onPressed: _search, child: Text(l10n.canonSearch)),
        ],
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 12,
        runSpacing: 8,
        children: [
          choice(l10n.canonAbout, _subject, names, (v) => _subject = v),
          choice(l10n.canonKind, _kind, {
            for (final kind in AssertionKind.values)
              kind.name: assertionKindText(l10n, kind),
          }, (v) => _kind = v),
          choice(l10n.canonStatus, _status, {
            for (final status in AssertionStatus.values)
              status.name: assertionStatusText(l10n, status),
          }, (v) => _status = v),
          choice(l10n.canonOrigin, _origin, {
            for (final origin in Origin.values)
              origin.name: originText(l10n, origin),
          }, (v) => _origin = v),
          SizedBox(
            width: 190,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.canonAsOf, style: theme.textTheme.small),
                const SizedBox(height: 4),
                ShadInput(
                  controller: _asOf,
                  keyboardType: TextInputType.number,
                  onSubmitted: (_) => _search(),
                ),
              ],
            ),
          ),
        ],
      ),
      if (canEdit) ...[
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ShadButton.outline(
            onPressed: () =>
                showStateFactDialog(context, novelId: widget.novelId),
            child: Text(l10n.canonState),
          ),
        ),
      ],
      const SizedBox(height: 12),
    ];

    return CustomScrollView(
      slivers: [
        SliverList.list(children: header),
        ...results.when(
          skipLoadingOnReload: true,
          skipLoadingOnRefresh: true,
          loading: () => [
            const SliverToBoxAdapter(
              child: SkeletonList(rows: 3, compact: true),
            ),
          ],
          error: (error, _) => [
            SliverToBoxAdapter(
              child: ErrorPanel(
                error: error,
                onRetry: () => ref.invalidate(canonSearchProvider(query)),
              ),
            ),
          ],
          data: (found) => [
            if (found.facts.isEmpty)
              SliverToBoxAdapter(child: EmptyState(message: l10n.bibleEmpty)),
            SliverList.builder(
              itemCount: found.facts.length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _Fact(
                  novelId: widget.novelId,
                  fact: found.facts[index],
                  names: names,
                  canEdit: canEdit,
                ),
              ),
            ),
            if (found.nextAfter != null)
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    if (found.moreError != null)
                      Text(
                        errorText(l10n, found.moreError!),
                        style: theme.textTheme.muted,
                      ),
                    ShadButton.ghost(
                      onPressed: found.loadingMore
                          ? null
                          : () => ref
                                .read(canonSearchProvider(query).notifier)
                                .loadMore(),
                      child: Text(l10n.loadMore),
                    ),
                  ],
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
          ],
        ),
      ],
    );
  }
}

class _Fact extends ConsumerWidget {
  const _Fact({
    required this.novelId,
    required this.fact,
    required this.names,
    required this.canEdit,
  });

  final String novelId;
  final AssertionView fact;
  final Map<String, String> names;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final knownTo = fact.knownTo;
    final retracted = fact.status == AssertionStatus.retracted;
    return ShadCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(sentenceOf(fact), style: theme.textTheme.p),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              ShadBadge.secondary(
                child: Text(assertionKindText(l10n, fact.kind)),
              ),
              if (fact.status != AssertionStatus.active)
                ShadBadge.destructive(
                  child: Text(assertionStatusText(l10n, fact.status)),
                ),
              ShadBadge.outline(child: Text(originText(l10n, fact.origin))),
            ],
          ),
          const SizedBox(height: 6),
          Text(holdsText(l10n, fact), style: theme.textTheme.muted),
          if (knownTo != null)
            Text(
              l10n.canonKnownTo(
                [for (final id in knownTo) names[id] ?? id].join(', '),
              ),
              style: theme.textTheme.muted,
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              ShadButton.outline(
                size: ShadButtonSize.sm,
                onPressed: () => showFactDialog(
                  context,
                  novelId: novelId,
                  assertionId: fact.id,
                ),
                child: Text(l10n.canonDetails),
              ),
              if (canEdit && !retracted) ...[
                if (fact.validTo == null)
                  ShadButton.ghost(
                    size: ShadButtonSize.sm,
                    onPressed: () => showCloseFactDialog(
                      context,
                      novelId: novelId,
                      fact: fact,
                    ),
                    child: Text(l10n.canonClose),
                  ),
                ShadButton.ghost(
                  size: ShadButtonSize.sm,
                  onPressed: () =>
                      showRetractDialog(context, novelId: novelId, fact: fact),
                  child: Text(l10n.canonRetract),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
