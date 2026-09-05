import 'package:equatable/equatable.dart';

import 'package:app/di/di.dart';
import 'package:app/features/auth/auth.dart';
import 'package:app/router.dart';
import 'package:app/ui/ui.dart';

class BadRoutePageBlocState extends Equatable {
  const BadRoutePageBlocState();

  @override
  List<Object> get props => [];
}

class BadRoutePageBloc extends PageBloc<BadRoutePageBlocState> {
  factory BadRoutePageBloc(PageHost pageHost) {
    return BadRoutePageBloc._(const BadRoutePageBlocState(), pageHost);
  }

  BadRoutePageBloc._(super.initialState, super.pageHost);

  void goHome() async {
    final session = await getIt<GetAuthSessionUseCase>()().first;
    if (isClosed) {
      return;
    }
    if (session.isSignedIn) {
      getIt<HomeRoute>().go();
    } else {
      getIt<SignInRoute>().go(fullscreenDialog: true);
    }
  }
}
