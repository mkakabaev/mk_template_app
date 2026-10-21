import 'package:ui/ui.dart';

abstract interface class OpenSignIn {
  void go({AppRouteTransition? transition});
}

abstract interface class OpenSignUp {
  void go({AppRouteTransition? transition});
}

abstract interface class SwitchToSignInRiverpod {
  void push();
}
