import 'dart:async';

import 'package:app/features/app/domain/use_cases/wait_for_app_bootstrap.dart';
import 'package:app/features/auth/domain/entities/auth_session.dart';
import 'package:app/features/auth/domain/entities/credentials_hint.dart';
import 'package:app/features/auth/domain/entities/sign_in_request.dart';
import 'package:app/features/auth/domain/entities/sign_up_request.dart';
import 'package:app/features/auth/domain/use_cases/get_auth_session.dart';
import 'package:app/features/auth/domain/use_cases/get_credentials_hint.dart';
import 'package:app/features/auth/domain/use_cases/sign_in_use_case.dart';
import 'package:app/features/auth/domain/use_cases/sign_out_use_case.dart';
import 'package:app/features/auth/domain/use_cases/sign_up_use_case.dart';
import 'package:app/navigation/routes/sign_in_route.dart';
import 'package:app/navigation/routes/sign_up_route.dart';
import 'package:core/core.dart';

import '../recording_navigation.dart';

class FakeGetAuthSessionUseCase implements GetAuthSessionUseCase {
  FakeGetAuthSessionUseCase(this.sessions);

  final ValueStream<AuthSession> sessions;

  @override
  Stream<AuthSession> call() => sessions;
}

class FakeWaitForAppBootstrapUseCase implements WaitForAppBootstrapUseCase {
  FakeWaitForAppBootstrapUseCase([Future<void>? established]) : _established = established ?? Future<void>.value();

  final Future<void> _established;

  @override
  Future<void> call() => _established;
}

class FakeGetCredentialsHintUseCase implements GetCredentialsHintUseCase {
  FakeGetCredentialsHintUseCase(Result<CredentialsHint?> result) : this.future(Future.value(result));

  FakeGetCredentialsHintUseCase.future(this.result);

  /// Does not complete. Use when the hint must not arrive during the test.
  factory FakeGetCredentialsHintUseCase.pending([Completer<Result<CredentialsHint?>>? pending]) =>
      FakeGetCredentialsHintUseCase.future((pending ?? Completer<Result<CredentialsHint?>>()).future);

  var calls = 0;
  FutureResult<CredentialsHint?> result;

  @override
  FutureResult<CredentialsHint?> call() {
    calls += 1;
    return result;
  }
}

class FakeSignInUseCase implements SignInUseCase {
  FakeSignInUseCase([Result<void>? result, BehaviorSubject<AuthSession>? sessions])
    : this.future(Future.value(result ?? Result.value(null)), sessions: sessions);

  FakeSignInUseCase.future(this.result, {this.sessions});

  /// Does not complete unless [pending] is completed by the test.
  factory FakeSignInUseCase.pending([Completer<Result<void>>? pending, BehaviorSubject<AuthSession>? sessions]) =>
      FakeSignInUseCase.future((pending ?? Completer<Result<void>>()).future, sessions: sessions);

  /// When set, a successful sign-in adds [AuthSession.signedIn] (mirrors real auth).
  final BehaviorSubject<AuthSession>? sessions;

  final requests = <SignInRequest>[];
  FutureResult<void> result;

  void returns(Result<void> value) => result = Future.value(value);

  void waitFor(Completer<Result<void>> pending) => result = pending.future;

  @override
  FutureResult<void> call(SignInRequest request) {
    requests.add(request);
    return result.then((value) {
      if (value.isValue) {
        sessions?.add(const AuthSession.signedIn());
      }
      return value;
    });
  }
}

class FakeSignUpUseCase implements SignUpUseCase {
  FakeSignUpUseCase([Result<void>? result]) : this.future(Future.value(result ?? Result.value(null)));

  FakeSignUpUseCase.future(this.result);

  final requests = <SignUpRequest>[];
  FutureResult<void> result;

  @override
  FutureResult<void> call(SignUpRequest request) {
    requests.add(request);
    return result;
  }
}

class FakeSignOutUseCase implements SignOutUseCase {
  var calls = 0;

  @override
  Future<void> call() {
    calls += 1;
    return Future.value();
  }
}

class RecordingSignUpRoute extends SignUpRoute with RecordingNavigation {}

class RecordingSignInRoute extends SignInRoute with RecordingNavigation {}
