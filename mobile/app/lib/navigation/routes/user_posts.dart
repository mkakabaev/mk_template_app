import 'package:posts/posts_ui.dart';
import 'package:users/users.dart';

import 'package:app/di/di.dart';

import '../route.dart';

@lazySingleton
class UserPostsRoute extends AppRoute implements OpenUserPosts {
  UserPostsRoute()
    : super(
        name: 'UserPostsRoute',
        path: ':$_userIdKey/posts',
        builder: (_, state) => PostsPage(userId: UserId.fromWire(state.pathParameters[_userIdKey]!)),
      );

  @override
  void push({required UserId userId}) => performPush(pathParameters: {_userIdKey: userId.toWire});
}

const _userIdKey = 'userId';
