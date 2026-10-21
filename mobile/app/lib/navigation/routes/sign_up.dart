import 'package:auth/auth.dart';
import 'package:auth/auth_ui.dart';

import 'package:app/di/di.dart';

import '../route.dart';

@lazySingleton
class SignUpRoute extends AppRoute with ParameterlessRoute implements OpenSignUp {
  SignUpRoute() : super(name: 'SignUpRoute', path: '/sign-up', builder: (_, _) => const SignUpPage());
}
