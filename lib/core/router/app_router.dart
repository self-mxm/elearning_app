import 'package:go_router/go_router.dart';

import 'app_routes.dart';
import 'app_shell.dart';
import 'placeholder_page.dart';

/// Routeur de l'application : 4 onglets dans une coquille commune.
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.catalogue,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.catalogue,
              builder: (context, state) =>
                  const PlaceholderPage(title: 'Catalogue'),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.monApprentissage,
              builder: (context, state) =>
                  const PlaceholderPage(title: 'Mon apprentissage'),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.studio,
              builder: (context, state) =>
                  const PlaceholderPage(title: 'Studio'),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.profil,
              builder: (context, state) =>
                  const PlaceholderPage(title: 'Profil'),
            ),
          ],
        ),
      ],
    ),
  ],
);
