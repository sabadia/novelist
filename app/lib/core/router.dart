import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novelist_app/features/admin/admin_page.dart';
import 'package:novelist_app/features/auth/connect_page.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/novels/novel_page.dart';
import 'package:novelist_app/features/novels/novels_page.dart';
import 'package:novelist_app/features/settings/settings_page.dart';
import 'package:novelist_app/features/shell/app_shell.dart';

/// Tells the router to look again when the session changes, without rebuilding it.
class _SessionListenable extends ChangeNotifier {
  _SessionListenable(Ref ref) {
    ref.listen(sessionProvider, (_, _) => notifyListeners());
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final listenable = _SessionListenable(ref);
  ref.onDispose(listenable.dispose);
  return GoRouter(
    refreshListenable: listenable,
    redirect: (context, state) {
      final session = ref.read(sessionProvider);
      if (session.isLoading) return null;
      final signedIn = session.value is SignedIn;
      final onConnect = state.matchedLocation == '/connect';
      if (!signedIn && !onConnect) return '/connect';
      if (signedIn && onConnect) return '/';
      return null;
    },
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(path: '/', builder: (context, state) => const NovelsPage()),
          GoRoute(
            path: '/novels/:id',
            redirect: (context, state) =>
                '/novels/${state.pathParameters['id']}/overview',
          ),
          GoRoute(
            path: '/novels/:id/:section',
            builder: (context, state) => NovelPage(
              novelId: state.pathParameters['id']!,
              section: state.pathParameters['section']!,
              sceneId: state.uri.queryParameters['scene'],
              jobId: state.uri.queryParameters['job'],
            ),
          ),
          GoRoute(
            path: '/admin',
            redirect: (context, state) => '/admin/status',
          ),
          GoRoute(
            path: '/admin/:section',
            builder: (context, state) =>
                AdminPage(section: state.pathParameters['section']!),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsPage(),
          ),
        ],
      ),
      GoRoute(
        path: '/connect',
        builder: (context, state) => const ConnectPage(),
      ),
    ],
  );
});
