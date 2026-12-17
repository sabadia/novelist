import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/format.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/features/admin/providers_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Who changed the server's configuration and which fields; never a value.
class AuditPage extends ConsumerWidget {
  const AuditPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final locale = Localizations.localeOf(context).toString();
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.auditHint, style: theme.textTheme.muted),
          const SizedBox(height: 16),
          AsyncView<List<AuditView>>(
            value: ref.watch(auditProvider),
            onRetry: () => ref.invalidate(auditProvider),
            skeleton: const SkeletonList(rows: 3, compact: true),
            empty: Text(l10n.auditNone, style: theme.textTheme.muted),
            data: (context, entries) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final entry in entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ShadCard(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(entry.action, style: theme.textTheme.large),
                              Text(
                                l10n.auditBy(entry.tokenName),
                                style: theme.textTheme.muted,
                              ),
                              if (entry.at != null)
                                Text(
                                  formatDateTime(entry.at!, locale),
                                  style: theme.textTheme.muted,
                                ),
                            ],
                          ),
                          if (entry.fields.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              entry.fields.join(', '),
                              style: theme.textTheme.small,
                            ),
                          ],
                        ],
                      ),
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
