import 'package:go_router/go_router.dart';

import 'package:app/di/di.dart';
import 'package:app/features/app/app_ui.dart';

import 'analytics_navigation_tracker.dart';
import 'auth_router_gate.dart';
import 'my_go_router.dart';
import 'my_route_extra.dart';
import 'my_transition_page.dart';
import 'routes/bad_route_page_route.dart';
import 'routes/home_route.dart';
import 'routes/launch_route.dart';
import 'routes/posts_route.dart';
import 'routes/settings_route.dart';
import 'routes/sign_in_route.dart';
import 'routes/sign_up_route.dart';
import 'routes/user_profile_route.dart';

MyGoRouter createAppRouter() {
  final authGate = getIt<AuthRouterGate>();
  final router = MyGoRouter.createApp(
    onException: (_, state, router) {
      getIt<BadRoutePageRoute>().go(uri: state.uri);
    },
    debugLogDiagnostics: true,
    initialLocation: getIt<LaunchRoute>().path,
    refreshListenable: authGate,
    redirect: authGate.redirect,
    routes: [
      getIt<LaunchRoute>(),
      getIt<SignInRoute>(),
      getIt<SignUpRoute>(),
      getIt<HomeRoute>(),
      getIt<BadRoutePageRoute>(),
      getIt<SettingsRoute>(),
      StatefulShellRoute.indexedStack(
        pageBuilder: (context, state, navigationShell) => MyTransitionPage(
          state,
          HomePage(navigationShell: navigationShell),
          // Used for redirects into home (extra cannot be set from redirect).
          routePresentation: const MyRoutePresentation(transition: .flip),
        ),
        branches: [
          StatefulShellBranch(routes: [getIt<PostsRoute>()]),
          StatefulShellBranch(routes: [getIt<UserProfileRoute>()]),
        ],
      ),
    ],
  );
  AnalyticsNavigationTracker(router).start();
  return router;
}
