import 'package:app/di/di.dart';
import 'package:app/features/posts/posts_ui.dart';

import '../my_route.dart';

import 'post_comments_route.dart';

@lazySingleton
class PostsRoute extends MyRoute with MyRouteParamlessGo {
  PostsRoute(PostCommentsRoute commentsRoute)
    : super(name: 'PostsRoute', path: '/posts', builder: (_, _) => const PostsPage(), routes: [commentsRoute]);
}
