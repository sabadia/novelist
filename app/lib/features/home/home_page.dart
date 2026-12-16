import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// A placeholder until the novel list exists: who is signed in, and a way out.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ShadTheme.of(context);
    final l10n = context.l10n;
    final session = ref.watch(sessionProvider).value;
    final signedIn = session is SignedIn ? session : null;
    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.appName, style: theme.textTheme.h1),
            const SizedBox(height: 8),
            if (signedIn != null) ...[
              Text(
                l10n.homeSignedInAs(
                  signedIn.identity.name,
                  roleText(l10n, signedIn.identity.role),
                ),
                style: theme.textTheme.muted,
              ),
              const SizedBox(height: 4),
              Text(signedIn.profile.name, style: theme.textTheme.small),
              const SizedBox(height: 16),
              ShadButton.outline(
                onPressed: () => ref.read(sessionProvider.notifier).signOut(),
                child: Text(l10n.signOut),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
