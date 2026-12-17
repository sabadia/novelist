import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/core/format.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/features/admin/token_dialogs.dart';
import 'package:novelist_app/features/admin/tokens_repository.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/novels/novels_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Tokens: who may use this server and what they reach.
class AccessPage extends ConsumerStatefulWidget {
  const AccessPage({super.key});

  @override
  ConsumerState<AccessPage> createState() => _AccessPageState();
}

class _AccessPageState extends ConsumerState<AccessPage> {
  AppError? _error;

  Future<void> _run(Future<void> Function() change) async {
    setState(() => _error = null);
    try {
      await change();
    } on AppError catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      ref.invalidate(tokensProvider);
    }
  }

  Future<void> _revoke(TokenView token) async {
    final l10n = context.l10n;
    final sure = await showShadDialog<bool>(
      context: context,
      builder: (context) => ShadDialog.alert(
        title: Text(l10n.tokenRevoke),
        description: Text(l10n.tokenRevokeConfirm(token.name)),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          ShadButton.destructive(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.tokenRevoke),
          ),
        ],
      ),
    );
    if (sure != true) return;
    await _run(() => ref.read(tokensRepositoryProvider)!.revoke(token.id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final session = ref.watch(sessionProvider).value;
    final mine = session is SignedIn ? session.identity.tokenId : null;
    final adultOn =
        ref.watch(serverInfoProvider).value?.features['adult_content'] == true;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.accessHint, style: theme.textTheme.muted),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ShadButton(
                onPressed: () => showTokenForm(context, pairing: false),
                child: Text(l10n.tokenNew),
              ),
              ShadButton.outline(
                onPressed: () => showTokenForm(context, pairing: true),
                child: Text(l10n.tokenPair),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            ShadAlert.destructive(description: Text(errorText(l10n, _error!))),
          ],
          const SizedBox(height: 16),
          AsyncView<List<TokenView>>(
            value: ref.watch(tokensProvider),
            onRetry: () => ref.invalidate(tokensProvider),
            skeleton: const SkeletonList(rows: 3, compact: true),
            empty: Text(l10n.tokensNone, style: theme.textTheme.muted),
            data: (context, tokens) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final token in tokens)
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
                              Text(token.name, style: theme.textTheme.large),
                              ShadBadge.secondary(
                                child: Text(
                                  roleName(l10n, Role.fromApi(token.role)),
                                ),
                              ),
                              if (token.revoked)
                                ShadBadge.destructive(
                                  child: Text(l10n.tokenRevoked),
                                ),
                              if (token.id == mine)
                                ShadBadge.outline(child: Text(l10n.tokenThis)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            token.expiresAt == null
                                ? l10n.tokenNoExpiry
                                : l10n.tokenExpires(
                                    formatDateTime(token.expiresAt!, locale),
                                  ),
                            style: theme.textTheme.muted,
                          ),
                          Text(
                            Role.fromApi(token.role) == Role.owner
                                ? l10n.tokenReachesAll
                                : l10n.tokenReaches(token.grants.length),
                            style: theme.textTheme.muted,
                          ),
                          if (adultOn)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: ShadSwitch(
                                value: token.adultContent,
                                onChanged: token.revoked
                                    ? null
                                    : (allowed) => _run(
                                        () => ref
                                            .read(tokensRepositoryProvider)!
                                            .setAdultContent(
                                              token.id,
                                              allowed: allowed,
                                            ),
                                      ),
                                label: Text(
                                  token.adultContent
                                      ? l10n.tokenAdultAllowed
                                      : l10n.tokenAdultNot,
                                ),
                              ),
                            ),
                          if (!token.revoked) ...[
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                ShadButton.outline(
                                  size: ShadButtonSize.sm,
                                  onPressed: () => showGrants(context, token),
                                  child: Text(l10n.grantsOpen),
                                ),
                                if (token.id != mine)
                                  ShadButton.ghost(
                                    size: ShadButtonSize.sm,
                                    onPressed: () => _revoke(token),
                                    child: Text(l10n.tokenRevoke),
                                  ),
                              ],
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
