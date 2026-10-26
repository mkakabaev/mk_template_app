import 'package:go_router/go_router.dart';

import 'package:app/di/di.dart';
import 'package:app/features/app/app_ui.dart';
import 'package:ui/ui.dart' show NavPresentation;

import 'analytics_navigation_tracker.dart';
import 'auth_router_gate.dart';
import 'router.dart';
import 'routes/bad_route_page.dart';
import 'routes/home.dart';
import 'routes/launch.dart';
import 'routes/posts.dart';
import 'routes/posts_riverpod.dart';
import 'routes/settings.dart';
import 'routes/settings_riverpod.dart';
import 'routes/sign_in.dart';
import 'routes/sign_in_riverpod.dart';
import 'routes/sign_up.dart';
import 'routes/user_profile.dart';
import 'routes/users.dart';
import 'transition_page.dart';

AppRouter createAppRouter() {
  final authGate = getIt<AuthRouterGate>();
  final badRoute = getIt<BadRoutePageRoute>();
  final launchRoute = getIt<LaunchRoute>();

  final router = AppRouter(
    onException: ({required Uri uri}) => badRoute.go(uri: uri),
    debugLogDiagnostics: true,
    initialLocation: launchRoute.path,
    refreshListenable: authGate,
    redirect: authGate.redirect,
    routes: [
      launchRoute,
      getIt<SignInRoute>(),
      getIt<SignInRiverpodRoute>(),
      getIt<SignUpRoute>(),
      getIt<HomeRoute>(),
      badRoute,
      getIt<SettingsRoute>(),
      getIt<SettingsRiverpodRoute>(),
      getIt<PostsRiverpodRoute>(),
      StatefulShellRoute.indexedStack(
        pageBuilder: (context, state, navigationShell) => NavTransitionPage(
          state,
          HomePage(navigationShell: navigationShell),
          const NavPresentation(transition: .launchFade),
        ),
        branches: [
          StatefulShellBranch(routes: [getIt<PostsRoute>()]),
          StatefulShellBranch(routes: [getIt<UsersRoute>()]),
          StatefulShellBranch(routes: [getIt<UserProfileRoute>()]),
        ],
      ),
    ],
  );
  AnalyticsNavigationTracker(router).start();
  return router;
}
