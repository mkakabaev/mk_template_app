import 'package:ui/ui.dart';

abstract interface class OpenSignIn {
  void go({NavTransition? transition});
}

abstract interface class OpenSignUp {
  void go({NavTransition? transition});
}

abstract interface class SwitchToSignInRiverpod {
  void push();
}
