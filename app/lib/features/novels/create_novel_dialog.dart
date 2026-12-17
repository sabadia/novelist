import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novelist_app/features/adult/adult.dart';
import 'package:novelist_app/features/novels/novel_draft.dart';
import 'package:novelist_app/features/novels/novel_form.dart';
import 'package:novelist_app/features/novels/novels_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

Future<void> showCreateNovelDialog(BuildContext context) {
  return showShadDialog<void>(
    context: context,
    builder: (_) => const _CreateNovelDialog(),
  );
}

class _CreateNovelDialog extends ConsumerWidget {
  const _CreateNovelDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ShadDialog(
      title: Text(l10n.newNovel),
      constraints: const BoxConstraints(maxWidth: 560),
      scrollable: true,
      actions: [
        ShadButton.ghost(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
      ],
      child: NovelForm(
        initial: const NovelDraft(),
        chooseLanguage: true,
        showContent: ref.watch(adultAvailableProvider),
        submitLabel: l10n.createNovel,
        busyLabel: l10n.creating,
        onSubmit: (draft) async {
          final repo = ref.read(novelsRepositoryProvider)!;
          final novel = await repo.create(
            title: draft.title,
            language: draft.language,
            premise: draft.premise,
            styleGuide: draft.styleGuide,
            content: draft.content?.toProfile(language: draft.language),
          );
          ref.invalidate(novelsProvider);
          if (context.mounted) {
            Navigator.of(context).pop();
            context.go('/novels/${novel.id}');
          }
        },
      ),
    );
  }
}
