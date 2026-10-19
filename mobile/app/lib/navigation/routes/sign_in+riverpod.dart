import 'package:app/di/di.dart';
import 'package:app/features/auth/auth_ui.dart';

import '../route.dart';

@lazySingleton
class SignInRiverpodRoute extends AppRoute {
  SignInRiverpodRoute()
    : super(name: 'SignInRiverpodRoute', path: '/sign-in-riverpod', builder: (_, _) => const SignInPageRiverpod());

  void push() => performPush();
}
