import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/features/admin/access_page.dart';
import 'package:novelist_app/features/admin/audit_page.dart';
import 'package:novelist_app/features/admin/limits_page.dart';
import 'package:novelist_app/features/admin/models_page.dart';
import 'package:novelist_app/features/admin/providers_page.dart';
import 'package:novelist_app/features/admin/status_page.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Where an owner looks after the server: who may use it today; the models and
/// limits come next. Everything here is the owner's and nobody else's.
class AdminPage extends ConsumerWidget {
  const AdminPage({super.key, required this.section});

  final String section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final session = ref.watch(sessionProvider).value;
    final isOwner = session is SignedIn && session.identity.role == Role.owner;
    final sections = <(String, String)>[
      ('status', l10n.adminStatus),
      ('access', l10n.adminAccess),
      ('providers', l10n.adminProviders),
      ('models', l10n.adminModels),
      ('limits', l10n.adminLimits),
      ('audit', l10n.adminAudit),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.adminTitle, style: theme.textTheme.h2),
          const SizedBox(height: 12),
          if (!isOwner)
            ShadAlert.destructive(description: Text(l10n.adminOwnerOnly))
          else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final (id, label) in sections)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child:
                          (id == section
                          ? ShadButton.secondary
                          : ShadButton.ghost)(
                            size: ShadButtonSize.sm,
                            onPressed: () => context.go('/admin/$id'),
                            child: Text(label),
                          ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: switch (section) {
                'status' => const StatusPage(),
                'providers' => const ProvidersPage(),
                'models' => const ModelsPage(),
                'limits' => const LimitsPage(),
                'audit' => const AuditPage(),
                _ => const AccessPage(),
              },
            ),
          ],
        ],
      ),
    );
  }
}
