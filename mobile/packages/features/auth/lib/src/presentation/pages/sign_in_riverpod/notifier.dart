import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:core/core.dart';
import 'package:ui/ui.dart';

import '../../../../di/di.dart';
import '../../../domain/entities/credentials_hint.dart';
import '../../../domain/entities/sign_in_request.dart';
import '../../../domain/use_cases/get_credentials_hint.dart';
import '../../../domain/use_cases/sign_in.dart';
import '../../../domain/use_cases/validate_password.dart';
import '../../../domain/use_cases/validate_username.dart';
import '../../../navigation_ports.dart';

part 'notifier.g.dart';

@riverpod
Future<CredentialsHint> credentialsHint(Ref _) async {
  final result = await getIt<GetCredentialsHintUseCase>()();
  return result.requiredValue;
}

@immutable
final class SignInPageRiverpodState extends Equatable {
  final String username;
  final String password;
  final bool isSubmitting;

  @override
  List<Object?> get props => [username, password, isSubmitting];

  bool get canSubmit => passwordValidation.isValid && usernameValidation.isValid && !isSubmitting;

  InputValidation get usernameValidation => const ValidateUsernameUseCase()(username);
  InputValidation get passwordValidation => const ValidatePasswordUseCase()(password, forSignUp: false);

  const SignInPageRiverpodState({required this.username, required this.password, required this.isSubmitting});

  SignInPageRiverpodState copyWith({String? username, String? password, bool? isSubmitting}) {
    return SignInPageRiverpodState(
      username: username ?? this.username,
      password: password ?? this.password,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

@riverpod
class SignInPageRiverpodNotifier extends _$SignInPageRiverpodNotifier {
  final SignInUseCase _signIn = getIt();
  final OpenSignUp _openSignUp = getIt();

  @override
  SignInPageRiverpodState build() {
    return const SignInPageRiverpodState(username: '', password: '', isSubmitting: false);
  }

  void applyHint(CredentialsHint hint) {
    state = state.copyWith(username: hint.username, password: hint.password);
  }

  void setUsername(String value) {
    state = state.copyWith(username: value.trim());
  }

  void setPassword(String value) {
    state = state.copyWith(password: value.trim());
  }

  void clear() {
    state = state.copyWith(username: '', password: '');
  }

  void openSignUp({NavTransition? transition}) {
    _openSignUp.go(transition: transition);
  }

  Future<AppError?> signIn() async {
    if (!state.canSubmit) {
      assert(false);
      return null;
    }

    state = state.copyWith(isSubmitting: true);
    final request = SignInRequest(username: state.username, password: state.password);
    final result = await _signIn(request);
    if (!ref.mounted) {
      return null;
    }
    state = state.copyWith(isSubmitting: false);
    if (result.isError) {
      return result.requiredError;
    }
    return null;
  }
}
