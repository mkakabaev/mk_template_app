import 'package:users/users_ui.dart';

import 'package:app/di/di.dart';

import '../route.dart';

import 'user_posts.dart';

@lazySingleton
class UsersRoute extends AppRoute with ParameterlessRoute {
  UsersRoute(UserPostsRoute userPostsRoute)
    : super(name: 'UsersRoute', path: '/users', builder: (_, _) => const UsersPage(), routes: [userPostsRoute]);
}
