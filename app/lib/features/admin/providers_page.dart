import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/features/admin/provider_dialogs.dart';
import 'package:novelist_app/features/admin/providers_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Provider connections: where models are called, and the key that signs in.
class ProvidersPage extends ConsumerStatefulWidget {
  const ProvidersPage({super.key});

  @override
  ConsumerState<ProvidersPage> createState() => _ProvidersPageState();
}

class _ProvidersPageState extends ConsumerState<ProvidersPage> {
  AppError? _error;

  Future<void> _run(Future<void> Function() change) async {
    setState(() => _error = null);
    try {
      await change();
    } on AppError catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      ref.invalidate(providersProvider);
      ref.invalidate(secretStoreProvider);
    }
  }

  Future<void> _delete(ProviderView provider) async {
    final l10n = context.l10n;
    final sure = await showShadDialog<bool>(
      context: context,
      builder: (context) => ShadDialog.alert(
        title: Text(l10n.providerDelete),
        description: Text(l10n.providerDeleteConfirm(provider.name)),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          ShadButton.destructive(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.providerDelete),
          ),
        ],
      ),
    );
    if (sure != true) return;
    await _run(
      () => ref.read(providersRepositoryProvider)!.delete(provider.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final store = ref.watch(secretStoreProvider).value;
    final canStore = store?.configured ?? true;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.providersHint, style: theme.textTheme.muted),
          if (store != null && !store.configured) ...[
            const SizedBox(height: 12),
            ShadAlert(description: Text(l10n.secretStoreOff)),
          ] else if (store != null && store.unreadableKeys > 0) ...[
            const SizedBox(height: 12),
            ShadAlert.destructive(
              description: Text(
                l10n.secretStoreUnreadable(store.unreadableKeys),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ShadButton(
              onPressed: () => showProviderForm(context, canStoreKey: canStore),
              child: Text(l10n.providerNew),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            ShadAlert.destructive(description: Text(errorText(l10n, _error!))),
          ],
          const SizedBox(height: 16),
          AsyncView<List<ProviderView>>(
            value: ref.watch(providersProvider),
            onRetry: () => ref.invalidate(providersProvider),
            skeleton: const SkeletonList(rows: 3, compact: true),
            empty: Text(l10n.providersNone, style: theme.textTheme.muted),
            data: (context, providers) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final provider in providers)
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
                              Text(provider.name, style: theme.textTheme.large),
                              ShadBadge.secondary(
                                child: Text(kindName(l10n, provider.provider)),
                              ),
                              if (!provider.hasKey)
                                ShadBadge.outline(
                                  child: Text(l10n.providerKeyNone),
                                )
                              else if (provider.keyReadable == false)
                                ShadBadge.destructive(
                                  child: Text(l10n.providerKeyUnreadable),
                                )
                              else
                                ShadBadge(child: Text(l10n.providerKeyStored)),
                            ],
                          ),
                          if (provider.baseUrl != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              provider.baseUrl!,
                              style: theme.textTheme.muted,
                            ),
                          ],
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              ShadButton.outline(
                                size: ShadButtonSize.sm,
                                onPressed: () => showProviderForm(
                                  context,
                                  existing: provider,
                                  canStoreKey: canStore,
                                ),
                                child: Text(l10n.providerEdit),
                              ),
                              if (canStore)
                                ShadButton.outline(
                                  size: ShadButtonSize.sm,
                                  onPressed: () =>
                                      showKeyForm(context, provider),
                                  child: Text(
                                    provider.hasKey
                                        ? l10n.providerReplaceKey
                                        : l10n.providerSetKey,
                                  ),
                                ),
                              if (provider.hasKey)
                                ShadButton.ghost(
                                  size: ShadButtonSize.sm,
                                  onPressed: () => _run(
                                    () => ref
                                        .read(providersRepositoryProvider)!
                                        .clearKey(provider.id),
                                  ),
                                  child: Text(l10n.providerClearKey),
                                ),
                              ShadButton.ghost(
                                size: ShadButtonSize.sm,
                                onPressed: () => _delete(provider),
                                child: Text(l10n.providerDelete),
                              ),
                            ],
                          ),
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
