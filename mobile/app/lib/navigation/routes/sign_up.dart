import 'package:app/di/di.dart';
import 'package:app/features/auth/auth_ui.dart';

import '../route.dart';

@lazySingleton
class SignUpRoute extends AppRoute with ParameterlessRoute {
  SignUpRoute() : super(name: 'SignUpRoute', path: '/sign-up', builder: (_, _) => const SignUpPage());
}
