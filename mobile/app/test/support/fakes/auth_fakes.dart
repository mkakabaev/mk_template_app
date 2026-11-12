import 'dart:async';

import 'package:app/features/app/domain/use_cases/wait_for_app_bootstrap.dart';
import 'package:app/navigation/routes/sign_in.dart';
import 'package:app/navigation/routes/sign_up.dart';
import 'package:auth/auth.dart';
import 'package:core/core.dart';

import '../recording_navigation.dart';

class FakeObserveAuthSessionUseCase(final ValueStream<AuthSession> sessions) implements ObserveAuthSessionUseCase {
  @override
  ValueStream<AuthSession> call() => sessions;
}

class FakeWaitForAppBootstrapUseCase implements WaitForAppBootstrapUseCase {
  new([Future<void>? established]) : _established = established ?? Future<void>.value();

  final Future<void> _established;

  @override
  Future<void> call() => _established;
}

class FakeGetCredentialsHintUseCase(var FutureResult<CredentialsHint> result) implements GetCredentialsHintUseCase {
  /// Does not complete. Use when the hint must not arrive during the test.
  factory pending([Completer<Result<CredentialsHint>>? pending]) =>
      .new((pending ?? Completer<Result<CredentialsHint>>()).future);

  var calls = 0;
  @override
  FutureResult<CredentialsHint> call() {
    calls += 1;
    return result;
  }
}

class FakeSignInUseCase implements SignInUseCase {
  new([Result<void>? result, BehaviorSubject<AuthSession>? sessions])
    : this.future(Future.value(result ?? Result.value(null)), sessions: sessions);

  new future(this.result, {this.sessions});

  /// Does not complete unless [pending] is completed by the test.
  factory pending([Completer<Result<void>>? pending, BehaviorSubject<AuthSession>? sessions]) =>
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
  new([Result<void>? result]) : this.future(Future.value(result ?? Result.value(null)));

  new future(this.result);

  final requests = <SignUpRequest>[];
  FutureResult<void> result;

  @override
  FutureResult<void> call(SignUpRequest request) {
    requests.add(request);
    return result;
  }
}

class FakeSignOutUseCase() implements SignOutUseCase {
  var calls = 0;

  @override
  Future<void> call() {
    calls += 1;
    return Future.value();
  }
}

class RecordingSignUpRoute() extends SignUpRoute with RecordingNavigation;

class RecordingSignInRoute() extends SignInRoute with RecordingNavigation;
