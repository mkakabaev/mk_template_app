import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:auth/auth.dart';
import 'package:auth/src/presentation/pages/sign_in/bloc.dart';
import 'package:core/core.dart';
import 'package:ui/testing.dart';
import 'package:ui/ui.dart';

import '../../../support/fakes/auth_fakes.dart';

/// Demo only: parallel of [bloc_test.dart] using package `bloc_test`.
///
/// For this PageBloc setup there is no significant benefit over the imperative
/// `test()` / `flutter_test` suite in [bloc_test.dart]. Pure emission lists are
/// a bit more declarative, but PageHost / nav side effects still land in
/// [verify], and Completer mid-flight checks stay awkward (see comments below).
void main() {
  const hint = CredentialsHint(username: 'ada', password: 'secret');

  late RecordingPageHost host;
  late FakeSignInUseCase signIn;
  late Completer<Result<CredentialsHint>> hintPending;
  late RecordingOpenSignUp openSignUp;

  setUp(() {
    host = RecordingPageHost();
    signIn = FakeSignInUseCase();
    hintPending = Completer<Result<CredentialsHint>>();
    openSignUp = RecordingOpenSignUp();
  });

  SignInBloc buildBloc(FakeGetCredentialsHintUseCase credentialsHint, {OpenSignUp? openSignUp}) {
    return SignInBloc(
      host,
      getCredentialsHint: credentialsHint,
      signIn: signIn,
      openSignUp: openSignUp ?? RecordingOpenSignUp(),
    );
  }

  group('credentials hint', () {
    // Clean win: act completes the future, expect lists the resulting state.
    blocTest<SignInBloc, SignInBlocState>(
      'emits the hint from the use case',
      build: () => buildBloc(FakeGetCredentialsHintUseCase.pending(hintPending)),
      act: (bloc) async {
        hintPending.complete(Result.value(hint));
        await pumpEventQueue();
      },
      expect: () => [
        const SignInBlocState(username: '', password: '', isSubmitting: false, hint: ValueState.loaded(hint)),
      ],
      verify: (_) => expect(host.errors, isEmpty),
    );

    blocTest<SignInBloc, SignInBlocState>(
      'keeps a hint failure on the state',
      build: () => buildBloc(FakeGetCredentialsHintUseCase(Result.error(AppError('offline')))),
      // Constructor-started fetch; empty act, wait for the microtask emit.
      wait: Duration.zero,
      expect: () => [
        SignInBlocState(
          username: '',
          password: '',
          isSubmitting: false,
          hint: ValueState.loadFailed(AppError('offline'), null),
        ),
      ],
      verify: (_) => expect(host.errors, isEmpty),
    );

    // Mid-flight assert (loading + call count) does not fit expect:; do it inside act.
    late FakeGetCredentialsHintUseCase credentialsHint;
    blocTest<SignInBloc, SignInBlocState>(
      'reloads a failed hint and shows only loading',
      build: () {
        credentialsHint = FakeGetCredentialsHintUseCase(Result.error(AppError('offline')));
        return buildBloc(credentialsHint);
      },
      act: (bloc) async {
        await pumpEventQueue();

        final pending = Completer<Result<CredentialsHint>>();
        credentialsHint.result = pending.future;
        bloc.reloadCredentialsHint();

        // Same asserts as the imperative suite — blocTest adds nothing here.
        expect(bloc.state.hint, const ValueState<CredentialsHint>.loading(null));
        expect(credentialsHint.calls, 2);

        pending.complete(Result.value(hint));
        await pumpEventQueue();
      },
      expect: () => [
        SignInBlocState(
          username: '',
          password: '',
          isSubmitting: false,
          hint: ValueState.loadFailed(AppError('offline'), null),
        ),
        const SignInBlocState(username: '', password: '', isSubmitting: false, hint: ValueState.loading(null)),
        const SignInBlocState(username: '', password: '', isSubmitting: false, hint: ValueState.loaded(hint)),
      ],
    );
  });

  group('fields', () {
    blocTest<SignInBloc, SignInBlocState>(
      'trims username and password',
      build: () => buildBloc(FakeGetCredentialsHintUseCase.pending()),
      act: (bloc) {
        bloc.setUsername('  ada  ');
        bloc.setPassword('  secret  ');
      },
      expect: () => [
        const SignInBlocState(username: 'ada', password: '', isSubmitting: false, hint: ValueState.loading(null)),
        const SignInBlocState(username: 'ada', password: 'secret', isSubmitting: false, hint: ValueState.loading(null)),
      ],
      verify: (bloc) => expect(bloc.state.canSubmit, isTrue),
    );

    blocTest<SignInBloc, SignInBlocState>(
      'cannot submit while a field is empty or a request is in flight',
      build: () {
        signIn.waitFor(Completer<Result<void>>());
        return buildBloc(FakeGetCredentialsHintUseCase.pending());
      },
      act: (bloc) {
        expect(bloc.state.canSubmit, isFalse);
        bloc.setUsername('ada');
        bloc.setPassword('secret');
        expect(bloc.state.canSubmit, isTrue);
        bloc.signIn();
        expect(bloc.state.isSubmitting, isTrue);
        expect(bloc.state.canSubmit, isFalse);
      },
      expect: () => [
        const SignInBlocState(username: 'ada', password: '', isSubmitting: false, hint: ValueState.loading(null)),
        const SignInBlocState(username: 'ada', password: 'secret', isSubmitting: false, hint: ValueState.loading(null)),
        const SignInBlocState(username: 'ada', password: 'secret', isSubmitting: true, hint: ValueState.loading(null)),
      ],
    );

    // Side effects are the real assertion; state emit is incidental.
    blocTest<SignInBloc, SignInBlocState>(
      'copies the hint into the fields',
      build: () => buildBloc(FakeGetCredentialsHintUseCase(Result.value(hint))),
      act: (bloc) async {
        await pumpEventQueue();
        bloc.applyCredentialsHint();
      },
      expect: () => [
        const SignInBlocState(username: '', password: '', isSubmitting: false, hint: ValueState.loaded(hint)),
        const SignInBlocState(username: 'ada', password: 'secret', isSubmitting: false, hint: ValueState.loaded(hint)),
      ],
      verify: (_) {
        expect(host.dropFocusCount, 1);
        expect(host.hideErrorCount, 1);
      },
    );
  });

  group('signIn', () {
    blocTest<SignInBloc, SignInBlocState>(
      'submits the trimmed credentials and clears submitting',
      build: () => buildBloc(FakeGetCredentialsHintUseCase.pending()),
      act: (bloc) async {
        bloc.setUsername('ada');
        bloc.setPassword('secret');
        bloc.signIn();
        await pumpEventQueue();
      },
      expect: () => [
        const SignInBlocState(username: 'ada', password: '', isSubmitting: false, hint: ValueState.loading(null)),
        const SignInBlocState(username: 'ada', password: 'secret', isSubmitting: false, hint: ValueState.loading(null)),
        const SignInBlocState(username: 'ada', password: 'secret', isSubmitting: true, hint: ValueState.loading(null)),
        const SignInBlocState(username: 'ada', password: 'secret', isSubmitting: false, hint: ValueState.loading(null)),
      ],
      verify: (_) {
        expect(signIn.requests, [const SignInRequest(username: 'ada', password: 'secret')]);
        expect(host.errors, isEmpty);
        expect(host.dropFocusCount, 1);
        expect(host.hideErrorCount, 1);
      },
    );

    final error = AppError('nope', type: .invalidCredentials);

    // Failure is almost entirely a PageHost side effect — expect: only sees isSubmitting flip.
    blocTest<SignInBloc, SignInBlocState>(
      'shows the use-case error when this page is still on top',
      build: () {
        signIn.returns(.error(error));
        return buildBloc(FakeGetCredentialsHintUseCase.pending());
      },
      act: (bloc) async {
        bloc.setUsername('ada');
        bloc.setPassword('secret');
        bloc.signIn();
        await pumpEventQueue();
      },
      expect: () => [
        const SignInBlocState(username: 'ada', password: '', isSubmitting: false, hint: ValueState.loading(null)),
        const SignInBlocState(username: 'ada', password: 'secret', isSubmitting: false, hint: ValueState.loading(null)),
        const SignInBlocState(username: 'ada', password: 'secret', isSubmitting: true, hint: ValueState.loading(null)),
        const SignInBlocState(username: 'ada', password: 'secret', isSubmitting: false, hint: ValueState.loading(null)),
      ],
      verify: (_) => expect(host.errors.single, error),
    );

    blocTest<SignInBloc, SignInBlocState>(
      'ignores the result when the page is no longer on top',
      build: () {
        signIn.returns(Result.error(AppError('nope')));
        host.isTopmostValue = false;
        return buildBloc(FakeGetCredentialsHintUseCase.pending());
      },
      act: (bloc) async {
        bloc.setUsername('ada');
        bloc.setPassword('secret');
        bloc.signIn();
        await pumpEventQueue();
      },
      expect: () => [
        const SignInBlocState(username: 'ada', password: '', isSubmitting: false, hint: ValueState.loading(null)),
        const SignInBlocState(username: 'ada', password: 'secret', isSubmitting: false, hint: ValueState.loading(null)),
        const SignInBlocState(username: 'ada', password: 'secret', isSubmitting: true, hint: ValueState.loading(null)),
        const SignInBlocState(username: 'ada', password: 'secret', isSubmitting: false, hint: ValueState.loading(null)),
      ],
      verify: (_) => expect(host.errors, isEmpty),
    );
  });

  blocTest<SignInBloc, SignInBlocState>(
    'signUp clears the fields and opens the sign-up route',
    build: () => buildBloc(FakeGetCredentialsHintUseCase.pending(), openSignUp: openSignUp),
    act: (bloc) {
      bloc.setUsername('ada');
      bloc.setPassword('secret');
      bloc.signUp();
    },
    expect: () => [
      const SignInBlocState(username: 'ada', password: '', isSubmitting: false, hint: ValueState.loading(null)),
      const SignInBlocState(username: 'ada', password: 'secret', isSubmitting: false, hint: ValueState.loading(null)),
      const SignInBlocState(username: '', password: '', isSubmitting: false, hint: ValueState.loading(null)),
    ],
    verify: (_) {
      expect(openSignUp.goCount, 1);
      expect(openSignUp.lastTransition, NavTransition.flip);
      expect(host.dropFocusCount, 1);
      expect(host.hideErrorCount, 1);
    },
  );
}
