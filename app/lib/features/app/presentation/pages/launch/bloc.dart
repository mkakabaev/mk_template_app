import 'dart:async';

import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

import 'package:app/di/di.dart';
import 'package:app/navigation/navigation.dart';
import 'package:app/router.dart';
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

  /// We need only the the very first AppBootstrapStateReady() state.
  /// In any case we will wait at least 2 seconds - just to get chances to show a spinner
  void _waitUntilAppIsReadyThenOpenUI() async {
    final readyStateFuture = getIt<GetAppBootstrapStateUseCase>()().firstOfType<AppBootstrapStateReady>();
    final waitAtLeastFuture = Future.delayed(const Duration(seconds: 2));
    final readyState = (await (readyStateFuture, waitAtLeastFuture).wait).$1;

    getIt<DeepLinks>().markReady();
    if (readyState.authenticated) {
      getIt<HomeRoute>().go();
    } else if (!getIt<DeepLinks>().consumePendingIfPublic()) {
      getIt<SignInRoute>().go(fullscreenDialog: true);
    }
  }
}
