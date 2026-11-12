import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:app/navigation/auth_router_gate.dart';
import 'package:ui/ui.dart';

@immutable
final class const LaunchPageBlocState() extends Equatable {
  @override
  List<Object> get props => [];
}

class LaunchPageBloc extends PageBloc<LaunchPageBlocState> {
  factory(PageHost pageHost, {required AuthRouterGate authRouterGate}) {
    return ._(const .new(), pageHost, authRouterGate);
  }

  new _(super.initialState, super.pageHost, AuthRouterGate authRouterGate) {
    // Gate owns bootstrap + min splash; redirects own post-launch destination.
    unawaited(authRouterGate.completeLaunch());
  }
}
