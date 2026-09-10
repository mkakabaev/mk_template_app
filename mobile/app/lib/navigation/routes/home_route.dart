import 'package:app/di/di.dart';

import '../my_route.dart';

import 'posts_route.dart';

@lazySingleton
class HomeRoute extends MyRoute {
  HomeRoute()
    : super(
        name: 'HomeRoute',
        path: '/',
        trackAnalytics: false,
        builder: (_, _) => throw UnimplementedError('Must not be called'),
        redirect: (context, state) => getIt<PostsRoute>().path, // Redirect to the first tab
      );

  // Pending deep links after sign-in are owned by AuthRouterGate — do not consume them here.
  // Shell pageBuilder defaults to flip when entering home.
  void go() {
    getIt<PostsRoute>().go();
  }
}
