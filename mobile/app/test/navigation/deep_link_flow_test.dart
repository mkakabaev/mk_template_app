import 'package:flutter/material.dart';

import 'package:flutter_test/flutter_test.dart';

import 'package:app/di/di.dart';
import 'package:app/features/auth/domain/entities/auth_session.dart';
import 'package:app/navigation/deep_links.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('signed-out warm link holds then opens comments after sign-in', (tester) async {
    final harness = await registerAppTestDependencies(session: const AuthSession.signedOut());
    await harness.deepLinks.start();
    await pumpApp(tester);

    expect(find.text('Sign In'), findsWidgets);

    harness.fakeDeepLinkSource?.emit(Uri.parse('mk-app://posts/12/comments'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(getIt<DeepLinks>().pending, '/posts/12/comments');
    expect(find.text('Sign In'), findsWidgets);
    expect(find.text('Comments'), findsNothing);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'ada');
    await tester.enterText(fields.at(1), 'secret');
    await tester.pump();

    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(getIt<DeepLinks>().pending, isNull);
    expect(find.text('Comments'), findsOneWidget);
  });
}
