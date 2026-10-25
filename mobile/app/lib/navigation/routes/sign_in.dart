import 'package:app/di/di.dart';
import 'package:auth/auth.dart';
import 'package:auth/auth_ui.dart';

import '../route.dart';

@lazySingleton
class SignInRoute extends AppRoute with ParameterlessRoute implements OpenSignIn {
  SignInRoute()
    : super(
        name: 'SignInRoute',
        path: '/sign-in',
        builder: (_, _) => const SignInPage(),
        presentation: const NavPresentation(transition: .modal, fullscreenDialog: true),
      );
}
