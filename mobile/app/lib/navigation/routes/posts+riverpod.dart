import 'package:app/di/di.dart';
import 'package:app/features/posts/posts_ui.dart';

import '../my_route.dart';

import 'post_comments+riverpod.dart';

@lazySingleton
class PostsRiverpodRoute extends MyRoute {
  PostsRiverpodRoute(PostCommentsRiverpodRoute commentsRoute)
    : super(
        name: 'PostsRiverpodRoute',
        path: '/posts-riverpod',
        builder: (_, _) => const PostsPageRiverpod(),
        routes: [commentsRoute],
      );

  void push() => performPush();
}
