import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/locale.dart';
import 'package:novelist_app/core/router.dart';
import 'package:novelist_app/design/theme.dart';
import 'package:novelist_app/design/theme_settings.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The root of the app: shadcn styling that follows the system light/dark mode
/// and the chosen accent, and the router.
class NovelistApp extends ConsumerWidget {
  const NovelistApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final settings = ref.watch(themeSettingsProvider);
    final systemAccent = ref.watch(systemAccentProvider);
    final session = ref.watch(sessionProvider);
    final locale = ref.watch(localeProvider).locale;
    if (session.isLoading) return const SizedBox.shrink();
    return ShadApp.router(
      title: 'Novelist',
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      localeListResolutionCallback: resolveLocale,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(
        Brightness.light,
        settings,
        systemAccent: systemAccent,
      ),
      darkTheme: AppTheme.build(
        Brightness.dark,
        settings,
        systemAccent: systemAccent,
      ),
      themeMode: settings.mode,
      routerConfig: router,
    );
  }
}
