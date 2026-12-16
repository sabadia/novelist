import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/router.dart';
import 'package:novelist_app/design/theme.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The root of the app: shadcn styling, system light/dark, and the router.
class NovelistApp extends ConsumerWidget {
  const NovelistApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return ShadApp.router(
      title: 'Novelist',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
