import 'package:equatable/equatable.dart';

import 'package:app/core/core.dart';
import 'package:app/router.dart';

class BadRoutePageBlocState extends Equatable {
  const BadRoutePageBlocState();

  @override
  List<Object> get props => [];
}

class BadRoutePageBloc extends PageBloc<BadRoutePageBlocState> {
  factory BadRoutePageBloc(PageController1 pageController) {
    return BadRoutePageBloc._(const BadRoutePageBlocState(), pageController);
  }

  BadRoutePageBloc._(super.initialState, super.pageController);

  void goHome() {
    assert(false, 'assertion_20251021_481602');
    // getIt<HomeRoute>().go();
  }
}
