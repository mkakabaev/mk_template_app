import 'package:app/di/di.dart';
import 'package:app/features/posts/posts_ui.dart';
import 'package:app/features/users/users.dart';

import '../my_route.dart';

@lazySingleton
class UserPostsRoute extends MyRoute {
  UserPostsRoute()
    : super(
        name: 'UserPostsRoute',
        path: ':$_userIdKey/posts',
        builder: (_, state) => PostsPage(userId: UserId.fromWire(state.pathParameters[_userIdKey]!)),
      );

  void push({required UserId userId}) => performPush(pathParameters: {_userIdKey: userId.toWire});
}

const _userIdKey = 'userId';
