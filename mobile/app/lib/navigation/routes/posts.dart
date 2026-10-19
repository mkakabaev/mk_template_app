import 'package:app/di/di.dart';
import 'package:app/features/posts/posts_ui.dart';

import '../route.dart';

import 'post_comments.dart';

@lazySingleton
class PostsRoute extends AppRoute with ParameterlessRoute {
  PostsRoute(PostCommentsRoute commentsRoute)
    : super(name: 'PostsRoute', path: '/posts', builder: (_, _) => const PostsPage(), routes: [commentsRoute]);
}
