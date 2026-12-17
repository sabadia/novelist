import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novelist_app/features/adult/adult.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Whether the novel is rated explicit.
bool isExplicit(NovelView novel) => novel.content.rating == Rating.explicit;

/// The small mark on an explicit novel.
class AdultBadge extends StatelessWidget {
  const AdultBadge({super.key});

  @override
  Widget build(BuildContext context) =>
      ShadBadge.destructive(child: Text(context.l10n.adultBadge));
}

/// Stands in front of an explicit novel until this device has confirmed, once,
/// that the person is an adult.
class AdultGate extends ConsumerWidget {
  const AdultGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShadAlert(description: Text(l10n.adultGateBody)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ShadButton(
                onPressed: () =>
                    ref.read(adultPrefsProvider.notifier).confirm(),
                child: Text(l10n.adultConfirmYes),
              ),
              ShadButton.outline(
                onPressed: () => context.go('/'),
                child: Text(l10n.backToNovels),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
