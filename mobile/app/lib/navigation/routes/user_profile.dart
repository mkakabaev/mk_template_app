import 'package:users/users_ui.dart';

import 'package:app/di/di.dart';

import '../route.dart';

@lazySingleton
class UserProfileRoute extends AppRoute with ParameterlessRoute {
  UserProfileRoute()
    : super(name: 'UserProfileRoute', path: '/user-profile', builder: (_, _) => const UserProfilePage());
}
