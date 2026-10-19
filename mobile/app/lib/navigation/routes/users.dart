import 'package:app/di/di.dart';
import 'package:app/features/users/users_ui.dart';

import '../route.dart';

import 'user_posts.dart';

@lazySingleton
class UsersRoute extends AppRoute with ParameterlessRoute {
  UsersRoute(UserPostsRoute userPostsRoute)
    : super(name: 'UsersRoute', path: '/users', builder: (_, _) => const UsersPage(), routes: [userPostsRoute]);
}
