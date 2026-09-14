import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/di/di.dart';
import 'package:app/features/auth/domain/entities/credentials_hint.dart';
import 'package:app/features/auth/domain/entities/sign_in_request.dart';
import 'package:app/features/auth/presentation/pages/sign_in/bloc.dart';
import 'package:app/navigation/my_route.dart';
import 'package:app/navigation/routes/sign_up_route.dart';

import '../../../../../support/fakes/auth_fakes.dart';
import '../../../../../support/recording_page_host.dart';
import '../../../../../support/test_get_it.dart';

void main() {
  const hint = CredentialsHint(username: 'ada', password: 'secret');

  late RecordingPageHost host;
  late FakeSignInUseCase signIn;

  setUp(() async {
    await resetTestGetIt();
    host = RecordingPageHost();
    signIn = FakeSignInUseCase();
  });

  tearDown(resetTestGetIt);

  SignInBloc buildBloc(FakeGetCredentialsHintUseCase credentialsHint) {
    final bloc = SignInBloc(host, getCredentialsHint: credentialsHint, signIn: signIn);
    addTearDown(() async {
      if (!bloc.isClosed) await bloc.close();
    });
    return bloc;
  }

  Future<void> settle() => pumpEventQueue();

  group('credentials hint', () {
    test('emits the hint from the use case', () async {
      final bloc = buildBloc(FakeGetCredentialsHintUseCase(Result.value(hint)));

      await settle();

      expect(bloc.state.hint, hint);
      expect(host.errors, isEmpty);
    });

    test('shows an error when the hint request fails', () async {
      final bloc = buildBloc(FakeGetCredentialsHintUseCase(Result.error(MyError('offline'))));

      await settle();

      expect(bloc.state.hint, isNull);
      expect(host.errors.single.message, 'Unable to get credentials hint: offline');
    });

    test('shows an error when no hint is available', () async {
      final bloc = buildBloc(FakeGetCredentialsHintUseCase(Result.value(null)));

      await settle();

      expect(bloc.state.hint, isNull);
      expect(host.errors.single.message, 'No credentials hint available');
    });

    test('does not emit after the bloc is closed', () async {
      final pending = Completer<Result<CredentialsHint?>>();
      final bloc = buildBloc(FakeGetCredentialsHintUseCase.pending(pending));
      await bloc.close();

      pending.complete(Result.value(hint));
      await settle();

      expect(bloc.state.hint, isNull);
      expect(host.errors, isEmpty);
    });
  });

  group('fields', () {
    test('trims username and password', () async {
      final bloc = buildBloc(FakeGetCredentialsHintUseCase.pending());

      bloc.setUsername('  ada  ');
      bloc.setPassword('  secret  ');

      expect(bloc.state.username, 'ada');
      expect(bloc.state.password, 'secret');
      expect(bloc.state.canSubmit, isTrue);
    });

    test('cannot submit while a field is empty or a request is in flight', () async {
      final pending = Completer<Result<void>>();
      signIn.waitFor(pending);
      final bloc = buildBloc(FakeGetCredentialsHintUseCase.pending());

      expect(bloc.state.canSubmit, isFalse);

      bloc.setUsername('ada');
      bloc.setPassword('secret');
      expect(bloc.state.canSubmit, isTrue);

      bloc.signIn();
      expect(bloc.state.isSubmitting, isTrue);
      expect(bloc.state.canSubmit, isFalse);
    });

    test('copies the hint into the fields', () async {
      final bloc = buildBloc(FakeGetCredentialsHintUseCase(Result.value(hint)));
      await settle();

      bloc.applyCredentialsHint();

      expect(bloc.state.username, 'ada');
      expect(bloc.state.password, 'secret');
      expect(host.dropFocusCount, 1);
      expect(host.hideErrorCount, 1);
    });
  });

  group('signIn', () {
    SignInBloc readyBloc() {
      final bloc = buildBloc(FakeGetCredentialsHintUseCase.pending());
      bloc.setUsername('ada');
      bloc.setPassword('secret');
      return bloc;
    }

    test('submits the trimmed credentials and clears submitting', () async {
      final bloc = readyBloc();

      bloc.signIn();
      await settle();

      expect(signIn.requests, [const SignInRequest(username: 'ada', password: 'secret')]);
      expect(bloc.state.isSubmitting, isFalse);
      expect(host.errors, isEmpty);
      expect(host.dropFocusCount, 1);
      expect(host.hideErrorCount, 1);
    });

    test('shows the use-case error when this page is still on top', () async {
      signIn.returns(Result.error(MyError.invalidCredentials('nope')));
      final bloc = readyBloc();

      bloc.signIn();
      await settle();

      expect(bloc.state.isSubmitting, isFalse);
      expect(host.errors.single.message, 'nope');
    });

    test('ignores the result when the page is no longer on top', () async {
      signIn.returns(Result.error(MyError('nope')));
      host.isTopmostValue = false;
      final bloc = readyBloc();

      bloc.signIn();
      await settle();

      expect(bloc.state.isSubmitting, isFalse);
      expect(host.errors, isEmpty);
    });

    test('does not emit after close while the request is in flight', () async {
      final pending = Completer<Result<void>>();
      signIn.waitFor(pending);
      final bloc = readyBloc();

      bloc.signIn();
      expect(bloc.state.isSubmitting, isTrue);
      await bloc.close();

      pending.complete(Result.error(MyError('late')));
      await settle();

      expect(host.errors, isEmpty);
    });
  });

  test('signUp clears the fields and opens the sign-up route', () async {
    final route = RecordingSignUpRoute();
    getIt.registerSingleton<SignUpRoute>(route);
    final bloc = buildBloc(FakeGetCredentialsHintUseCase.pending());
    bloc.setUsername('ada');
    bloc.setPassword('secret');

    bloc.signUp();

    expect(bloc.state.username, isEmpty);
    expect(bloc.state.password, isEmpty);
    expect(route.goCount, 1);
    expect(route.lastTransition, MyRouteTransition.flip);
    expect(host.dropFocusCount, 1);
    expect(host.hideErrorCount, 1);
  });
}
