import 'package:app/di/di.dart';
import 'package:app/features/posts/posts_ui.dart';
import 'package:app/features/users/users.dart';

import '../my_route.dart';

import 'post_comments+riverpod.dart';

@lazySingleton
class PostsRiverpodRoute extends MyRoute {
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

  void push({UserId? userId}) =>
      performPush(queryParameters: userId == null ? const <String, String>{} : {_userIdKey: userId.toWire});
}

const _userIdKey = 'userId';
