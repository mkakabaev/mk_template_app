import 'package:auth/auth.dart';
import 'package:auth/auth_ui.dart';

import 'package:app/di/di.dart';

import '../route.dart';

@lazySingleton
class SignInRiverpodRoute extends AppRoute implements SwitchToSignInRiverpod {
  SignInRiverpodRoute()
    : super(name: 'SignInRiverpodRoute', path: '/sign-in-riverpod', builder: (_, _) => const SignInPageRiverpod());

  @override
  void push() => performPush();
}
