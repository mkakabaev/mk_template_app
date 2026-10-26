import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:auth/auth.dart';
import 'package:auth/auth_ui.dart';
import 'package:auth/di/di.dart';
import 'package:core/core.dart';
import 'package:ui/testing.dart';
import 'package:ui/ui.dart';

import '../../../support/fakes/auth_fakes.dart';
import '../../../support/pump_page.dart';
import '../../../support/test_get_it.dart';

void main() {
  setUp(resetTestGetIt);
  tearDown(resetTestGetIt);

  testWidgets('inserts the credentials hint and submits them', (tester) async {
    final signInResult = Completer<Result<void>>();
    final hintResult = Completer<Result<CredentialsHint>>();
    final hint = FakeGetCredentialsHintUseCase.future(hintResult.future);
    final signIn = FakeSignInUseCase.future(signInResult.future);
    getIt
      ..registerSingleton<GetCredentialsHintUseCase>(hint)
      ..registerSingleton<SignInUseCase>(signIn)
      ..registerSingleton<OpenSignUp>(RecordingOpenSignUp());
    await pumpPage(tester, const ProviderScope(child: SignInPageRiverpod()));
    expect(find.text('Loading...'), findsOneWidget);

    hintResult.complete(Result.value(const CredentialsHint(username: 'ada', password: 'secret')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(hint.calls, 1);
    expect(find.text('Username: ada'), findsOneWidget);
    expect(find.text('Password: secret'), findsOneWidget);

    await tester.ensureVisible(find.text('Insert'));
    await tester.tap(find.text('Insert'));
    await tester.pump();

    final fields = tester.widgetList<TextField>(find.byType(TextField)).toList();
    expect(fields.first.controller?.text, 'ada');
    expect(fields[1].controller?.text, 'secret');

    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pump();

    expect(signIn.requests, [const SignInRequest(username: 'ada', password: 'secret')]);
    expect(find.byType(AppProgressIndicator), findsOneWidget);

    signInResult.complete(Result.value(null));
    await tester.pump();

    expect(find.byType(AppProgressIndicator), findsNothing);
  });

  testWidgets('shows a credentials hint failure in the widget', (tester) async {
    final host = RecordingPageHost();
    getIt
      ..registerSingleton<GetCredentialsHintUseCase>(FakeGetCredentialsHintUseCase(Result.error(AppError('offline'))))
      ..registerSingleton<SignInUseCase>(FakeSignInUseCase())
      ..registerSingleton<OpenSignUp>(RecordingOpenSignUp());

    await pumpPage(tester, ProviderScope(child: SignInPageRiverpod(host: host)));
    await tester.pump();

    expect(host.errors, isEmpty);
    expect(find.text('offline'), findsOneWidget);
    expect(find.text('Reload'), findsOneWidget);
  });

  testWidgets('shows only loading while reloading a failed credentials hint', (tester) async {
    final hint = FakeGetCredentialsHintUseCase(Result.error(AppError('offline')));
    getIt
      ..registerSingleton<GetCredentialsHintUseCase>(hint)
      ..registerSingleton<SignInUseCase>(FakeSignInUseCase())
      ..registerSingleton<OpenSignUp>(RecordingOpenSignUp());

    await pumpPage(tester, const ProviderScope(child: SignInPageRiverpod()));
    await tester.pump();

    final pending = Completer<Result<CredentialsHint>>();
    hint.result = pending.future;
    await tester.ensureVisible(find.text('Reload'));
    await tester.tap(find.text('Reload'));
    await tester.pump();

    expect(find.text('Loading...'), findsOneWidget);
    expect(find.text('offline'), findsNothing);
    expect(find.text('Reload'), findsNothing);
  });

  testWidgets('reloads the credentials hint', (tester) async {
    final hint = FakeGetCredentialsHintUseCase(
      Result.value(const CredentialsHint(username: 'ada', password: 'secret')),
    );
    getIt
      ..registerSingleton<GetCredentialsHintUseCase>(hint)
      ..registerSingleton<SignInUseCase>(FakeSignInUseCase())
      ..registerSingleton<OpenSignUp>(RecordingOpenSignUp());

    await pumpPage(tester, const ProviderScope(child: SignInPageRiverpod()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(hint.calls, 1);

    await tester.ensureVisible(find.text('Reload'));
    await tester.tap(find.text('Reload'));
    await tester.pump();

    expect(hint.calls, 2);
    expect(find.text('Username: ada'), findsOneWidget);
  });

  testWidgets('skips a sign-in error when the page is not topmost', (tester) async {
    final host = RecordingPageHost();
    final signIn = FakeSignInUseCase(Result.error(AppError('nope')));
    getIt
      ..registerSingleton<GetCredentialsHintUseCase>(
        FakeGetCredentialsHintUseCase(Result.value(const CredentialsHint(username: 'ada', password: 'secret'))),
      )
      ..registerSingleton<SignInUseCase>(signIn)
      ..registerSingleton<OpenSignUp>(RecordingOpenSignUp());

    await pumpPage(tester, ProviderScope(child: SignInPageRiverpod(host: host)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Insert'));
    await tester.pump();
    host.isTopmostValue = false;

    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pump();

    expect(signIn.requests, [const SignInRequest(username: 'ada', password: 'secret')]);
    expect(host.errors, isEmpty);
  });
}
