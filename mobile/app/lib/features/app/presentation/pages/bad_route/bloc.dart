import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:app/navigation/routes/home.dart';
import 'package:ui/ui.dart';

@immutable
final class BadRoutePageBlocState extends Equatable {
  const BadRoutePageBlocState();

  @override
  List<Object> get props => [];
}

class BadRoutePageBloc extends PageBloc<BadRoutePageBlocState> {
  final HomeRoute _homeRoute;

  factory BadRoutePageBloc(PageHost pageHost, {required HomeRoute homeRoute}) {
    return BadRoutePageBloc._(const BadRoutePageBlocState(), pageHost, homeRoute);
  }

  BadRoutePageBloc._(super.initialState, super.pageHost, this._homeRoute);

  void goHome() {
    // AuthRouterGate redirects signed-out users to sign-in.
    _homeRoute.go();
  }
}
