import 'package:app/di/di.dart';
import 'package:app/features/users/users_ui.dart';

import '../route.dart';

@lazySingleton
class UserProfileRoute extends AppRoute with ParameterlessRoute {
  UserProfileRoute()
    : super(name: 'UserProfileRoute', path: '/user-profile', builder: (_, _) => const UserProfilePage());
}
