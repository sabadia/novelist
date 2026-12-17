import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/design/pressable.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/features/adult/adult.dart';
import 'package:novelist_app/features/adult/adult_widgets.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/novels/create_novel_dialog.dart';
import 'package:novelist_app/features/novels/novels_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The novels this token can reach, and a way to start a new one.
class NovelsPage extends ConsumerWidget {
  const NovelsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final session = ref.watch(sessionProvider).value;
    final canCreate = session is SignedIn && session.identity.can(Role.editor);
    final novels = ref.watch(novelsProvider);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.novelsTitle, style: theme.textTheme.h2),
              ),
              if (canCreate)
                ShadButton(
                  onPressed: () => showCreateNovelDialog(context),
                  child: Text(l10n.newNovel),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: AsyncView<List<NovelView>>(
              value: novels,
              onRetry: () => ref.invalidate(novelsProvider),
              empty: EmptyState(
                message: canCreate ? l10n.novelsEmpty : l10n.novelsEmptyViewer,
                action: canCreate
                    ? ShadButton(
                        onPressed: () => showCreateNovelDialog(context),
                        child: Text(l10n.newNovel),
                      )
                    : null,
              ),
              data: (context, items) {
                final hide = ref.watch(adultPrefsProvider).hide;
                final shown = [
                  for (final n in items)
                    if (!(hide && isExplicit(n))) n,
                ];
                final hidden = items.length - shown.length;
                return ListView.separated(
                  itemCount: shown.length + (hidden > 0 ? 1 : 0),
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) => index == shown.length
                      ? Text(
                          l10n.adultHidden(hidden),
                          style: theme.textTheme.muted,
                        )
                      : _NovelCard(novel: shown[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NovelCard extends StatelessWidget {
  const _NovelCard({required this.novel});

  final NovelView novel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final language = novel.language == NovelViewLanguageEnum.bn
        ? l10n.novelLanguageBn
        : l10n.novelLanguageEn;
    return Pressable(
      onTap: () => context.go('/novels/${novel.id}'),
      child: ShadCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(novel.title, style: theme.textTheme.large),
                ),
                if (isExplicit(novel)) ...[
                  const AdultBadge(),
                  const SizedBox(width: 8),
                ],
                ShadBadge.secondary(child: Text(language)),
              ],
            ),
            if (novel.premise.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                novel.premise,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.muted,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
