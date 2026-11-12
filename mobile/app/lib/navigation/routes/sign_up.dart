import 'package:app/di/di.dart';
import 'package:auth/auth.dart';
import 'package:auth/auth_ui.dart';

import '../route.dart';

@lazySingleton
class SignUpRoute extends AppRoute with ParameterlessRoute implements OpenSignUp {
  new() : super(name: 'SignUpRoute', path: '/sign-up', builder: (_, _) => const SignUpPage());
}
