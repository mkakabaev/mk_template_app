import 'package:app/router.dart';
import 'package:equatable/equatable.dart';

import 'package:app/di/di.dart';
import 'package:app/features/auth/auth.dart';
import 'package:app/ui/ui.dart';

class HomePageBlocState extends Equatable {
  const HomePageBlocState();

  @override
  List<Object> get props => [];
}

class HomePageBloc extends PageBloc<HomePageBlocState> {
  factory HomePageBloc(PageHost pageHost) {
    return HomePageBloc._(const HomePageBlocState(), pageHost);
  }

  HomePageBloc._(super.initialState, super.pageHost) {
    // Subscribe to the AuthSession. This will be used to determine if we can can continue to the home page
    // or if we need to redirect the user to the sign_in page. Note that this happened after the initial
    // page routing (i.e. after LaunchPage is displayed and AppBootstrapState is ready to display the UI)
    disposeBag.subscriptions <<
        getIt<GetAuthSessionUseCase>()().listen((state) {
          if (!state.isSignedIn) {
            getIt<SignInRoute>().go(fullscreenDialog: true);
          }
        });
  }
}
