import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/shell/command_palette.dart';
import 'package:novelist_app/features/shell/config_banner.dart';
import 'package:novelist_app/features/shell/commands.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Below this width the navigation moves to the bottom of the screen.
const wideBreakpoint = 840.0;

/// The frame around every signed-in screen: a sidebar on a wide window and a
/// bottom bar on a narrow one, and Ctrl/Cmd-K for the command palette.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ShadTheme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= wideBreakpoint;
    final location = GoRouterState.of(context).matchedLocation;
    final shown = _visibleDestinations(ref);
    final index = _indexFor(location, shown);

    void search() => showCommandPalette(context);

    final session = ref.watch(sessionProvider).value;
    final page = session is SignedIn
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (session.notSaved)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: ShadAlert(
                    description: Text(context.l10n.tokenNotSaved),
                  ),
                ),
              if (!location.startsWith('/admin/status')) const ConfigBanner(),
              Expanded(child: child),
            ],
          )
        : child;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): search,
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): search,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: theme.colorScheme.background,
          body: SafeArea(
            child: wide
                ? Row(
                    children: [
                      SizedBox(
                        width: 232,
                        child: _Sidebar(
                          destinations: shown,
                          selected: index,
                          onSearch: search,
                        ),
                      ),
                      Container(width: 1, color: theme.colorScheme.border),
                      Expanded(child: page),
                    ],
                  )
                : Column(
                    children: [
                      Expanded(child: page),
                      Container(height: 1, color: theme.colorScheme.border),
                      _BottomBar(
                        destinations: shown,
                        selected: index,
                        onSearch: search,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  List<Destination> _visibleDestinations(WidgetRef ref) {
    final session = ref.watch(sessionProvider).value;
    final identity = session is SignedIn ? session.identity : null;
    return [
      for (final d in destinations)
        if (identity == null || identity.role.atLeast(d.minRole)) d,
    ];
  }

  int _indexFor(String location, List<Destination> shown) {
    var best = 0;
    var bestLength = -1;
    for (var i = 0; i < shown.length; i++) {
      final path = shown[i].path;
      final matches = path == '/' ? location == '/' : location.startsWith(path);
      if (matches && path.length > bestLength) {
        best = i;
        bestLength = path.length;
      }
    }
    return best;
  }
}

class _Sidebar extends ConsumerWidget {
  const _Sidebar({
    required this.destinations,
    required this.selected,
    required this.onSearch,
  });

  final List<Destination> destinations;
  final int selected;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final session = ref.watch(sessionProvider).value;
    final signedIn = session is SignedIn ? session : null;
    final modifier = isApplePlatform() ? '⌘' : 'Ctrl';
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
            child: Text(l10n.appName, style: theme.textTheme.large),
          ),
          ShadButton.outline(
            onPressed: onSearch,
            mainAxisAlignment: MainAxisAlignment.start,
            leading: const Icon(LucideIcons.search, size: 16),
            trailing: Text('$modifier K', style: theme.textTheme.muted),
            child: Flexible(
              child: Text(
                l10n.searchPlaceholder,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.muted,
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < destinations.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: (i == selected ? ShadButton.secondary : ShadButton.ghost)(
                onPressed: () => context.go(destinations[i].path),
                mainAxisAlignment: MainAxisAlignment.start,
                leading: Icon(destinations[i].icon, size: 16),
                child: Text(destinations[i].label(l10n)),
              ),
            ),
          const Spacer(),
          if (signedIn != null) ...[
            Text(signedIn.profile.name, style: theme.textTheme.small),
            Text(signedIn.identity.name, style: theme.textTheme.muted),
            const SizedBox(height: 8),
            ShadButton.ghost(
              onPressed: () => ref.read(sessionProvider.notifier).signOut(),
              mainAxisAlignment: MainAxisAlignment.start,
              leading: const Icon(LucideIcons.logOut, size: 16),
              child: Text(l10n.signOut),
            ),
          ],
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.destinations,
    required this.selected,
    required this.onSearch,
  });

  final List<Destination> destinations;
  final int selected;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          for (var i = 0; i < destinations.length; i++)
            Expanded(
              child: _BarItem(
                icon: destinations[i].icon,
                label: destinations[i].label(l10n),
                selected: i == selected,
                onTap: () => context.go(destinations[i].path),
              ),
            ),
          ShadIconButton.ghost(
            onPressed: onSearch,
            icon: Icon(
              LucideIcons.search,
              size: 18,
              semanticLabel: context.l10n.searchLabel,
            ),
          ),
        ],
      ),
    );
  }
}

/// Whether to show ⌘ rather than Ctrl in the hint.
bool isApplePlatform() =>
    defaultTargetPlatform == TargetPlatform.macOS ||
    defaultTargetPlatform == TargetPlatform.iOS;

/// One place in the phone's bottom bar: the icon above its name. The name scales down
/// instead of overflowing, whatever its length or language.
class _BarItem extends StatelessWidget {
  const _BarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final color = selected
        ? theme.colorScheme.secondaryForeground
        : theme.colorScheme.mutedForeground;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? theme.colorScheme.secondary : null,
            borderRadius: theme.radius,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: theme.textTheme.small.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
