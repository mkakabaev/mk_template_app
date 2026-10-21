import 'package:posts/posts.dart';
import 'package:posts/posts_ui.dart';
import 'package:users/users.dart';

import 'package:app/di/di.dart';

import '../route.dart';

import 'post_comments_riverpod.dart';

@lazySingleton
class PostsRiverpodRoute extends AppRoute implements SwitchToPostsRiverpod {
  PostsRiverpodRoute(PostCommentsRiverpodRoute commentsRoute)
    : super(
        name: 'PostsRiverpodRoute',
        path: '/posts-riverpod',
        builder: (_, state) {
          final rawUserId = state.uri.queryParameters[_userIdKey];
          return PostsPageRiverpod(userId: rawUserId == null ? null : UserId.fromWire(rawUserId));
        },
        routes: [commentsRoute],
      );

  @override
  void push({UserId? userId}) =>
      performPush(queryParameters: userId == null ? const <String, String>{} : {_userIdKey: userId.toWire});
}

const _userIdKey = 'userId';
