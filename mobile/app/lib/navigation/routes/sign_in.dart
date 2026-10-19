import 'package:app/di/di.dart';
import 'package:app/features/auth/auth_ui.dart';

import '../route.dart';

@lazySingleton
class SignInRoute extends AppRoute with ParameterlessRoute {
  SignInRoute()
    : super(
        name: 'SignInRoute',
        path: '/sign-in',
        builder: (_, _) => const SignInPage(),
        presentation: const AppRoutePresentation(fullscreenDialog: true),
      );
}
