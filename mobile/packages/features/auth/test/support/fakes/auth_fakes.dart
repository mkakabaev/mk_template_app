import 'dart:async';

import 'package:auth/auth.dart';
import 'package:core/core.dart';
import 'package:ui/ui.dart';

class FakeObserveAuthSessionUseCase implements ObserveAuthSessionUseCase {
  FakeObserveAuthSessionUseCase(this.sessions);

  final ValueStream<AuthSession> sessions;

  @override
  ValueStream<AuthSession> call() => sessions;
}

class FakeGetCredentialsHintUseCase implements GetCredentialsHintUseCase {
  FakeGetCredentialsHintUseCase(Result<CredentialsHint> result) : this.future(Future.value(result));

  FakeGetCredentialsHintUseCase.future(this.result);

  /// Does not complete. Use when the hint must not arrive during the test.
  factory FakeGetCredentialsHintUseCase.pending([Completer<Result<CredentialsHint>>? pending]) =>
      FakeGetCredentialsHintUseCase.future((pending ?? Completer<Result<CredentialsHint>>()).future);

  var calls = 0;
  FutureResult<CredentialsHint> result;

  @override
  FutureResult<CredentialsHint> call() {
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
  FutureResult<void> call(SignInRequest request) async {
    requests.add(request);
    final value = await result;
    if (value.isValue) {
      sessions?.add(const AuthSession.signedIn('1'));
    }
    return value;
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

class RecordingOpenSignUp implements OpenSignUp {
  var goCount = 0;
  NavTransition? lastTransition;

  @override
  void go({NavTransition? transition}) {
    goCount += 1;
    lastTransition = transition;
  }
}

class FakeRiverpodPagesGate implements RiverpodPagesGate {
  FakeRiverpodPagesGate({this.shouldShowRiverpodPages = true});

  @override
  final bool shouldShowRiverpodPages;
}
