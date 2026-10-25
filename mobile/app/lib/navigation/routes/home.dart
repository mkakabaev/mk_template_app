import 'package:app/di/di.dart';

import '../route.dart';

import 'posts.dart';

@lazySingleton
class HomeRoute extends AppRoute {
  HomeRoute()
    : super(
        name: 'HomeRoute',
        path: '/',
        trackAnalytics: false,
        builder: (_, _) => throw UnimplementedError('Must not be called'),
        presentation: const NavPresentation(transition: .launchFade),
        redirect: (context, state) => getIt<PostsRoute>().path, // Redirect to the first tab
      );

  // Pending deep links after sign-in are owned by AuthRouterGate — do not consume them here.
  // Shell pageBuilder defaults to flip when entering home.
  void go() {
    getIt<PostsRoute>().go();
  }
}
