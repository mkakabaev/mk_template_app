import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:core/core.dart';
import 'package:ui/ui.dart';

import '../../../domain/entities/sign_up_request.dart';
import '../../../domain/use_cases/sign_up.dart';
import '../../../domain/use_cases/validate_password.dart';
import '../../../domain/use_cases/validate_username.dart';
import '../../../navigation_ports.dart';

@immutable
final class SignUpPageBlocState extends Equatable {
  final String username;
  final String password;
  final bool isSubmitting;

  const SignUpPageBlocState({required this.username, required this.password, required this.isSubmitting});

  SignUpPageBlocState copyWith({String? username, String? password, bool? isSubmitting}) {
    return SignUpPageBlocState(
      username: username ?? this.username,
      password: password ?? this.password,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  List<Object?> get props => [username, password, isSubmitting];

  bool get canSubmit => passwordValidation.isValid && usernameValidation.isValid && !isSubmitting;

  InputValidation get usernameValidation => const ValidateUsernameUseCase()(username);
  InputValidation get passwordValidation => const ValidatePasswordUseCase()(password, forSignUp: true);
}

class SignUpPageBloc extends PageBloc<SignUpPageBlocState> {
  final SignUpUseCase _signUp;
  final OpenSignIn _openSignIn;

  factory SignUpPageBloc(PageHost pageHost, {required SignUpUseCase signUp, required OpenSignIn openSignIn}) {
    const initialState = SignUpPageBlocState(username: '', password: '', isSubmitting: false);
    return SignUpPageBloc._(initialState, pageHost, signUp, openSignIn);
  }

  SignUpPageBloc._(super.initialState, super.pageHost, this._signUp, this._openSignIn);

  void setUsername(String value) {
    emit(state.copyWith(username: value.trim()));
  }

  void setPassword(String value) {
    emit(state.copyWith(password: value.trim()));
  }

  void signUp() async {
    if (!state.canSubmit) {
      assert(false);
      return;
    }

    pageHost.dropFocus();
    pageHost.hideErrors();
    emit(state.copyWith(isSubmitting: true));
    final request = SignUpRequest(username: state.username, password: state.password);
    final result = await _signUp(request);

    if (isClosed) {
      return;
    }
    emit(state.copyWith(isSubmitting: false));
    if (!pageHost.isTopmost) {
      return;
    }

    if (result.isError) {
      pageHost.showError(result.requiredError);
      return;
    }
    // Navigation: AuthRouterGate reacts to signed-in session (pending deep link or home).
  }

  void goToSignIn() {
    pageHost.dropFocus();
    pageHost.hideErrors();
    emit(state.copyWith(password: '', username: ''));

    _openSignIn.go(transition: .fade);
  }
}
