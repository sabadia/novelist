import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show LucideIcons;
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/design/theme_settings.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/l10n/l10n.dart';

/// One thing the command palette can do.
class AppCommand {
  const AppCommand({
    required this.id,
    required this.label,
    required this.icon,
    required this.run,
    this.keywords = const [],
    this.minRole = Role.viewer,
  });

  final String id;
  final String label;
  final IconData icon;

  /// Extra words that find it (in the person's language and in English).
  final List<String> keywords;
  final Role minRole;
  final void Function(BuildContext context, WidgetRef ref) run;
}

/// Where the app can go; the sidebar, the bottom bar and the palette share it.
class Destination {
  const Destination({
    required this.path,
    required this.icon,
    required this.label,
    this.minRole = Role.viewer,
  });

  final String path;
  final IconData icon;
  final String Function(AppLocalizations l10n) label;
  final Role minRole;
}

final destinations = <Destination>[
  Destination(
    path: '/',
    icon: LucideIcons.bookOpen,
    label: (l10n) => l10n.navNovels,
  ),
  Destination(
    path: '/admin',
    icon: LucideIcons.shield,
    label: (l10n) => l10n.navAdmin,
    minRole: Role.owner,
  ),
  Destination(
    path: '/settings',
    icon: LucideIcons.settings,
    label: (l10n) => l10n.navSettings,
  ),
];

/// The commands this person can use, in the language of the interface.
List<AppCommand> commandsFor(AppLocalizations l10n, Identity? identity) {
  final all = <AppCommand>[
    AppCommand(
      id: 'go.novels',
      label: l10n.commandGoNovels,
      icon: LucideIcons.bookOpen,
      keywords: const ['novels', 'home', 'books'],
      run: (context, ref) => context.go('/'),
    ),
    AppCommand(
      id: 'go.settings',
      label: l10n.commandGoSettings,
      icon: LucideIcons.settings,
      keywords: const ['settings', 'preferences', 'appearance'],
      run: (context, ref) => context.go('/settings'),
    ),
    AppCommand(
      id: 'theme.system',
      label: l10n.commandThemeSystem,
      icon: LucideIcons.monitor,
      keywords: const ['theme', 'system', 'auto'],
      run: (context, ref) =>
          ref.read(themeSettingsProvider.notifier).setMode(ThemeMode.system),
    ),
    AppCommand(
      id: 'theme.light',
      label: l10n.commandThemeLight,
      icon: LucideIcons.sun,
      keywords: const ['theme', 'light', 'day'],
      run: (context, ref) =>
          ref.read(themeSettingsProvider.notifier).setMode(ThemeMode.light),
    ),
    AppCommand(
      id: 'theme.dark',
      label: l10n.commandThemeDark,
      icon: LucideIcons.moon,
      keywords: const ['theme', 'dark', 'night'],
      run: (context, ref) =>
          ref.read(themeSettingsProvider.notifier).setMode(ThemeMode.dark),
    ),
    AppCommand(
      id: 'server.switch',
      label: l10n.commandSwitchServer,
      icon: LucideIcons.server,
      keywords: const ['server', 'connect', 'account'],
      run: (context, ref) async {
        await ref.read(sessionProvider.notifier).signOut();
      },
    ),
    AppCommand(
      id: 'session.signout',
      label: l10n.signOut,
      icon: LucideIcons.logOut,
      keywords: const ['sign out', 'log out', 'logout'],
      run: (context, ref) => ref.read(sessionProvider.notifier).signOut(),
    ),
  ];
  return [
    for (final command in all)
      if (identity == null || identity.role.atLeast(command.minRole)) command,
  ];
}

/// The commands matching what was typed: every word must be found in the
/// label or a keyword, in any order, ignoring case. Nothing typed lists all.
List<AppCommand> searchCommands(List<AppCommand> commands, String query) {
  final words = query
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return commands;
  return [
    for (final command in commands)
      if (words.every((word) {
        final haystack = '${command.label} ${command.keywords.join(' ')}'
            .toLowerCase();
        return haystack.contains(word);
      }))
        command,
  ];
}
