import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/di/di.dart';
import 'package:app/features/auth/auth_ui.dart';
import 'package:app/features/auth/domain/entities/credentials_hint.dart';
import 'package:app/features/auth/domain/entities/sign_in_request.dart';
import 'package:app/features/auth/domain/use_cases/get_credentials_hint.dart';
import 'package:app/features/auth/domain/use_cases/sign_in_use_case.dart';

import '../../../../../support/fakes/auth_fakes.dart';
import '../../../../../support/pump_page.dart';
import '../../../../../support/test_get_it.dart';

void main() {
  setUp(resetTestGetIt);
  tearDown(resetTestGetIt);

  testWidgets('inserts the credentials hint and submits them', (tester) async {
    final signInResult = Completer<Result<void>>();
    final hintResult = Completer<Result<CredentialsHint?>>();
    final hint = FakeGetCredentialsHintUseCase.future(hintResult.future);
    final signIn = FakeSignInUseCase.future(signInResult.future);
    getIt.registerSingleton<GetCredentialsHintUseCase>(hint);
    getIt.registerSingleton<SignInUseCase>(signIn);
    await pumpPage(tester, const SignInPage());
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
    expect(fields[0].controller?.text, 'ada');
    expect(fields[1].controller?.text, 'secret');

    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pump();

    expect(signIn.requests, [const SignInRequest(username: 'ada', password: 'secret')]);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    signInResult.complete(Result.value(null));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
