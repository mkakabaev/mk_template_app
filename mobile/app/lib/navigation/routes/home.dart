import 'package:app/di/di.dart';

import '../route.dart';

import 'posts.dart';

@lazySingleton
class HomeRoute extends AppRoute {
  // Redirect to the first tab
  final PostsRoute _postsRoute;

  HomeRoute(this._postsRoute)
    : super(
        name: 'HomeRoute',
        path: '/',
        trackAnalytics: false,
        builder: (_, _) => throw UnimplementedError('Must not be called'),
        presentation: const NavPresentation(transition: .launchFade),
        redirect: (context, state) => _postsRoute.path,
      );

  // Pending deep links after sign-in are owned by AuthRouterGate — do not consume them here.
  // Shell pageBuilder defaults to flip when entering home.
  void go() => _postsRoute.go();
}
