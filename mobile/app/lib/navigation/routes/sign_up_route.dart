import 'package:app/di/di.dart';
import 'package:app/features/auth/auth_ui.dart';

import '../my_route.dart';

@lazySingleton
class SignUpRoute extends MyRoute with MyRouteParamlessGo {
  SignUpRoute() : super(name: 'SignUpRoute', path: '/sign-up', builder: (_, _) => const SignUpPage());
}
