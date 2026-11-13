import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:app/navigation/routes/home.dart';
import 'package:ui/ui.dart';

@immutable
final class const BadRoutePageBlocState() extends Equatable {
  @override
  List<Object> get props => [];
}

class BadRoutePageBloc extends PageBloc<BadRoutePageBlocState> {
  final HomeRoute _homeRoute;

  factory(PageHost pageHost, {required HomeRoute homeRoute}) {
    return ._(const BadRoutePageBlocState(), pageHost, homeRoute);
  }

  new _(super.initialState, super.pageHost, this._homeRoute);

  void goHome() {
    // AuthRouterGate redirects signed-out users to sign-in.
    _homeRoute.go();
  }
}
