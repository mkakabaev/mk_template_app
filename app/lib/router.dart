import 'package:go_router/go_router.dart';

import 'package:app/di/di.dart';
import 'package:app/features/app/app_ui.dart';
import 'package:app/features/auth/auth_ui.dart';
import 'package:app/features/comments/comments_ui.dart';
import 'package:app/features/posts/posts.dart';
import 'package:app/features/posts/posts_ui.dart';
import 'package:app/features/users/users_ui.dart';
import 'package:app/navigation/navigation.dart';

@lazySingleton
class PostsRoute extends MyRoute with MyRouteParamlessGo {
  PostsRoute(PostCommentsRoute commentsRoute)
    : super(path: '/posts', builder: (_, _) => const PostsPage(), routes: [commentsRoute]);
}

@lazySingleton
class PostCommentsRoute extends MyRoute {
  PostCommentsRoute()
    : super(
        path: ':postId/comments',
        builder: (_, state) => PostCommentsPage(
          postId: int.parse(state.pathParameters['postId']!),
          post: state.extra as Post?,
        ),
      );

  void go({required int postId, Post? post}) =>
      performGo(pathParameters: {'postId': '$postId'}, extra: post);

  void push({required int postId, Post? post}) =>
      performPush(pathParameters: {'postId': '$postId'}, extra: post);
}

@lazySingleton
class UserProfileRoute extends MyRoute with MyRouteParamlessGo {
  UserProfileRoute() : super(path: '/user-profile', builder: (_, _) => const UserProfilePage());
}

@lazySingleton
class LaunchRoute extends MyRoute {
  LaunchRoute() : super(path: "/launch", builder: (_, _) => const LaunchPage());
}

@lazySingleton
class BadRoutePageRoute extends MyRoute {
  BadRoutePageRoute()
    : super(
        path: "/404",
        builder: (_, state) => BadRoutePage(uri: state.extra is Uri ? state.extra as Uri : state.uri),
      );

  void go({required Uri uri}) => performGo(extra: uri);
}

@lazySingleton
class SignInRoute extends MyRoute with MyRouteParamlessGo {
  SignInRoute() : super(path: "/sign-in", builder: (_, _) => const SignInPage());
}

@lazySingleton
class SignUpRoute extends MyRoute with MyRouteParamlessGo {
  SignUpRoute() : super(path: "/sign-up", builder: (_, _) => const SignUpPage());
}

@lazySingleton
class HomeRoute extends MyRoute {
  HomeRoute()
    : super(
        path: "/",
        builder: (_, _) => throw UnimplementedError('Must not be called'),
        redirect: (context, state) => getIt<PostsRoute>().path, // Redirect to the first tab
        redirectTransition: MyRouteTransition.flip,
      );

  // As this is a redirect route, it does not make sense to set up transition params here
  // If you need to set up transition params then perform the go() from the concrete tab route
  void go() {
    if (getIt<DeepLinks>().consumePending()) {
      return;
    }
    // Go to the first tab immediately to avoid redirection flickering
    getIt<PostsRoute>().go(transition: MyRouteTransition.flip);
  }
}

final router = MyGoRouter(
  onException: (_, state, router) {
    getIt<BadRoutePageRoute>().go(uri: state.uri);
  },
  debugLogDiagnostics: true,
  initialLocation: getIt<LaunchRoute>().path,
  routes: [
    getIt<LaunchRoute>(),
    getIt<SignInRoute>(),
    getIt<SignUpRoute>(),
    getIt<HomeRoute>(),
    getIt<BadRoutePageRoute>(),
    StatefulShellRoute.indexedStack(
      pageBuilder: (context, state, navigationShell) => MyTransitionPage(state, HomePage(navigationShell: navigationShell)),
      branches: [
        StatefulShellBranch(routes: [getIt<PostsRoute>()]),
        StatefulShellBranch(routes: [getIt<UserProfileRoute>()]),
      ],
    ),
  ],
);
