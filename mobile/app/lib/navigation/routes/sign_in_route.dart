import 'package:app/di/di.dart';
import 'package:app/features/auth/auth_ui.dart';

import '../my_route.dart';

@lazySingleton
class SignInRoute extends MyRoute with MyRouteParamlessGo {
  SignInRoute()
    : super(
        name: 'SignInRoute',
        path: '/sign-in',
        builder: (_, _) => const SignInPage(),
        presentation: const MyRoutePresentation(fullscreenDialog: true),
      );
}
