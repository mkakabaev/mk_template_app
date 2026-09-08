import 'dart:async';

import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

import 'package:app/di/di.dart';
import 'package:app/navigation/auth_router_gate.dart';
import 'package:app/ui/ui.dart';

import '../../../domain/entities/app_bootstrap_state.dart';
import '../../../domain/use_cases/get_app_bootstrap_state.dart';

class LaunchPageBlocState extends Equatable {
  const LaunchPageBlocState();

  @override
  List<Object> get props => [];
}

class LaunchPageBloc extends PageBloc<LaunchPageBlocState> {
  factory LaunchPageBloc(PageHost pageHost) {
    return LaunchPageBloc._(const LaunchPageBlocState(), pageHost);
  }

  LaunchPageBloc._(super.initialState, super.pageHost) {
    _waitUntilAppIsReadyThenOpenUI();
  }

  void _waitUntilAppIsReadyThenOpenUI() async {
    // We need the very first AppBootstrapStateReady() state only.
    // In any case we will wait at least 2 seconds - just to get chances to show a spinner
    final readyStateFuture = getIt<GetAppBootstrapStateUseCase>()().firstOfType<AppBootstrapStateReady>();
    final waitAtLeastFuture = Future.delayed(const Duration(seconds: 2));
    await (readyStateFuture, waitAtLeastFuture).wait;

    // AuthRouterGate top-level redirect owns the post-launch destination.
    getIt<AuthRouterGate>().markReady();
  }
}
