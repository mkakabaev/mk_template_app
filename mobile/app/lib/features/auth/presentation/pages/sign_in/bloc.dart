import 'package:flutter/foundation.dart';

import 'package:equatable/equatable.dart';

import 'package:app/di/di.dart';
import 'package:app/navigation/routes/sign_up.dart';
import 'package:app/ui/ui.dart';
import 'package:core/core.dart';

import '../../../domain/entities/credentials_hint.dart';
import '../../../domain/entities/sign_in_request.dart';
import '../../../domain/use_cases/get_credentials_hint.dart';
import '../../../domain/use_cases/sign_in.dart';
import '../../../domain/use_cases/validate_password.dart';
import '../../../domain/use_cases/validate_username.dart';

@immutable
final class SignInBlocState extends Equatable {
  final String username;
  final String password;
  final bool isSubmitting;
  final ValueState<CredentialsHint> hint;

  const SignInBlocState({
    required this.username,
    required this.password,
    required this.isSubmitting,
    required this.hint,
  });

  SignInBlocState copyWith({
    String? username,
    String? password,
    bool? isSubmitting,
    ValueState<CredentialsHint>? hint,
  }) {
    return SignInBlocState(
      username: username ?? this.username,
      password: password ?? this.password,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      hint: hint ?? this.hint,
    );
  }

  @override
  List<Object?> get props => [username, password, isSubmitting, hint];

  bool get canSubmit => passwordValidation.isValid && usernameValidation.isValid && !isSubmitting;
  bool get showHint {
    final value = hint.value;
    return value != null && (username != value.username || password != value.password);
  }

  InputValidation get usernameValidation => const ValidateUsernameUseCase()(username);
  InputValidation get passwordValidation => const ValidatePasswordUseCase()(password, forSignUp: false);
}

class SignInBloc extends PageBloc<SignInBlocState> {
  final GetCredentialsHintUseCase _getCredentialsHint;
  final SignInUseCase _signIn;

  factory SignInBloc(
    PageHost pageHost, {
    required GetCredentialsHintUseCase getCredentialsHint,
    required SignInUseCase signIn,
  }) {
    const initialState = SignInBlocState(
      username: '',
      password: '',
      isSubmitting: false,
      hint: ValueState.loading(null),
    );
    return SignInBloc._(initialState, pageHost, getCredentialsHint, signIn);
  }

  SignInBloc._(super.initialState, super.pageHost, this._getCredentialsHint, this._signIn) {
    _fetchCredentialsHint();
  }

  // At the very beginning we will ask for user credentials hint from the local API
  // (random seeded demo user). Handy for development; not a production use case.
  void _fetchCredentialsHint() async {
    emit(state.copyWith(hint: state.hint.startLoading()));
    final result = await _getCredentialsHint();
    if (isClosed) {
      return;
    }
    emit(state.copyWith(hint: state.hint.endLoading(result)));
  }

  void reloadCredentialsHint() {
    if (state.hint.isLoading) {
      return;
    }
    _fetchCredentialsHint();
  }

  void applyCredentialsHint() {
    pageHost.dropFocus(); // ? move to page ?
    pageHost.hideErrors();

    final hint = state.hint.value;
    if (hint == null) {
      assert(false);
      return;
    }
    emit(state.copyWith(username: hint.username, password: hint.password));
  }

  void setUsername(String value) {
    emit(state.copyWith(username: value.trim()));
  }

  void setPassword(String value) {
    emit(state.copyWith(password: value.trim()));
  }

  void signIn() async {
    if (!state.canSubmit) {
      assert(false);
      return;
    }

    // perform sign_in
    pageHost.dropFocus(); // ? move to page ?
    pageHost.hideErrors();
    emit(state.copyWith(isSubmitting: true));
    final request = SignInRequest(username: state.username, password: state.password);
    final result = await _signIn(request);

    // Finalize the procedure. The user might have closed this dialog before the result was returned
    // Also, we don't want to proceed if the user has already switched to a child page (Sign Up, for instance)
    if (isClosed) {
      return;
    }
    emit(state.copyWith(isSubmitting: false));
    if (!pageHost.isTopmost) {
      return;
    }

    // handle error
    if (result.isError) {
      pageHost.showError(result.requiredError);
      return;
    }
    // Navigation: AuthRouterGate reacts to signed-in session (pending deep link or home).
  }

  void signUp() {
    pageHost.dropFocus();
    pageHost.hideErrors();
    emit(state.copyWith(password: '', username: ''));
    getIt<SignUpRoute>().go(transition: .flip);
  }
}
