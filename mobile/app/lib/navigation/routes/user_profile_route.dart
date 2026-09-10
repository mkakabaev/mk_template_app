import 'package:app/di/di.dart';
import 'package:app/features/users/users_ui.dart';

import '../my_route.dart';

@lazySingleton
class UserProfileRoute extends MyRoute with MyRouteParamlessGo {
  UserProfileRoute()
    : super(name: 'UserProfileRoute', path: '/user-profile', builder: (_, _) => const UserProfilePage());
}
