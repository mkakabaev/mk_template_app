import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:app/navigation/auth_router_gate.dart';
import 'package:ui/ui.dart';

@immutable
final class LaunchPageBlocState extends Equatable {
  const LaunchPageBlocState();

  @override
  List<Object> get props => [];
}

class LaunchPageBloc extends PageBloc<LaunchPageBlocState> {
  factory LaunchPageBloc(PageHost pageHost, {required AuthRouterGate authRouterGate}) {
    return LaunchPageBloc._(const LaunchPageBlocState(), pageHost, authRouterGate);
  }

  LaunchPageBloc._(super.initialState, super.pageHost, AuthRouterGate authRouterGate) {
    // Gate owns bootstrap + min splash; redirects own post-launch destination.
    unawaited(authRouterGate.completeLaunch());
  }
}
