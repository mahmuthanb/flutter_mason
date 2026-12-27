import 'package:{{name.snakeCase()}}/application/feature/home/home.dart';
import 'package:{{name.snakeCase()}}/application/feature/root/root.dart';
import 'package:{{name.snakeCase()}}/application/feature/settings/settings.dart';
import 'package:go_router/go_router.dart';

abstract final class AppRoutes {
  static const home = '/home';
  static const homeSettings = '/home/settings';
  static const settings = '/settings';
}

/// Created once: rebuilding the app must not reset the navigation state.
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    GoRoute(path: '/', redirect: (_, _) => AppRoutes.home),
    // Each branch is a bottom navigation tab with its own navigation stack.
    // The order must match the items in RootPage.
    StatefulShellRoute.indexedStack(
      builder: (_, _, navigationShell) =>
          RootPage(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (_, _) => const HomePage(),
              routes: [
                GoRoute(
                  path: 'settings',
                  builder: (_, _) => const SettingsPage(),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.settings,
              builder: (_, _) => const SettingsPage(),
            ),
          ],
        ),
      ],
    ),
  ],
);
