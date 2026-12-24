import 'package:go_router/go_router.dart';

import '../../features/auth/screens/auth_page.dart';
import '../../features/auth/screens/profil_page.dart';
import '../../features/catalogue/screens/catalogue_page.dart';
import '../../features/catalogue/screens/course_detail_page.dart';
import '../../features/instructeur/screens/course_form_page.dart';
import '../../features/instructeur/screens/studio_page.dart';
import '../../features/mon_apprentissage/screens/lesson_reader_page.dart';
import '../../features/mon_apprentissage/screens/mon_apprentissage_page.dart';
import 'app_routes.dart';
import 'app_shell.dart';

/// Routeur de l'application : 4 onglets dans une coquille commune + parcours B.
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.catalogue,
  routes: [
    GoRoute(
      path: AppRoutes.connexion,
      builder: (context, state) => const AuthPage(),
    ),
    GoRoute(
      path: AppRoutes.studioNouveauCours,
      builder: (context, state) => CourseFormPage(
        onBack: () => context.canPop()
            ? context.pop()
            : context.go(AppRoutes.studio),
      ),
    ),
    GoRoute(
      path: AppRoutes.studioModifierCours,
      builder: (context, state) {
        final coursId =
            int.tryParse(state.pathParameters['coursId'] ?? '') ?? 0;
        return CourseFormPage(
          coursId: coursId,
          onBack: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.studio),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.coursDetail,
      builder: (context, state) {
        final coursId = int.tryParse(state.pathParameters['coursId'] ?? '') ?? 0;
        return CourseDetailPage(
          coursId: coursId,
          onBack: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.catalogue),
          onEnrolled: (_) => context.go(AppRoutes.monApprentissage),
          onAuthRequired: () => context.push(AppRoutes.connexion),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.lessonReader,
      builder: (context, state) {
        final inscriptionId =
            int.tryParse(state.pathParameters['inscriptionId'] ?? '') ?? 0;
        final leconId = int.tryParse(state.pathParameters['leconId'] ?? '') ?? 0;
        return LessonReaderPage(
          inscriptionId: inscriptionId,
          leconId: leconId,
          onBack: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.monApprentissage),
          onOpenLesson: (nextLeconId) => context.pushReplacement(
            AppRoutes.lessonReaderPath(
              inscriptionId: inscriptionId,
              leconId: nextLeconId,
            ),
          ),
        );
      },
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.catalogue,
              builder: (context, state) => CataloguePage(
                onCourseTap: (coursId) =>
                    context.push(AppRoutes.coursDetailPath(coursId)),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.monApprentissage,
              builder: (context, state) => MonApprentissagePage(
                onSignIn: () => context.push(AppRoutes.connexion),
                onOpenCourse: (inscriptionId, leconId) {
                  if (leconId != null) {
                    context.push(
                      AppRoutes.lessonReaderPath(
                        inscriptionId: inscriptionId,
                        leconId: leconId,
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.studio,
              builder: (context, state) => const StudioPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.profil,
              builder: (context, state) => const ProfilPage(),
            ),
          ],
        ),
      ],
    ),
  ],
);
