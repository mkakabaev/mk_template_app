import 'package:app/di/di.dart';

import '../deep_links.dart';
import '../my_route.dart';

import 'posts_route.dart';

@lazySingleton
class HomeRoute extends MyRoute {
  HomeRoute()
    : super(
        path: '/',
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
