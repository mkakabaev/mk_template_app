import 'package:equatable/equatable.dart';

import 'package:app/di/di.dart';
import 'package:app/router.dart';
import 'package:app/ui/ui.dart';

class SignUpPageBlocState extends Equatable {
  const SignUpPageBlocState();

  @override
  List<Object?> get props => [];
}

class SignUpPageBloc extends PageBloc<SignUpPageBlocState> {
  factory SignUpPageBloc(PageHost pageHost) {
    return SignUpPageBloc._(const SignUpPageBlocState(), pageHost);
  }

  SignUpPageBloc._(super.initialState, super.pageHost);

  void goToSignIn() {
    getIt<SignInRoute>().go();
  }
}
