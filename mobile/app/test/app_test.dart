import 'package:flutter/material.dart';

import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/auth/domain/entities/auth_session.dart';
import 'package:app/features/settings/settings.dart';

import 'support/pump_app.dart';

void main() {
  testWidgets('signed-out session lands on sign-in after launch', (tester) async {
    await registerAppTestDependencies(session: const AuthSession.signedOut());
    await pumpApp(tester);

    expect(find.text('Sign In'), findsWidgets);
    expect(find.text('Posts'), findsNothing);
  });

  testWidgets('signed-in session lands on posts after launch', (tester) async {
    await registerAppTestDependencies(session: const AuthSession.signedIn('1'));
    await pumpApp(tester);

    expect(find.text('Posts'), findsWidgets);
    expect(find.text('Sample post'), findsOneWidget);
    expect(find.text('Sign In'), findsNothing);
  });

  testWidgets('applies the selected theme mode reactively', (tester) async {
    final harness = await registerAppTestDependencies(
      session: const AuthSession.signedIn('1'),
      themeMode: AppThemeMode.light,
    );
    await pumpApp(tester);

    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode, ThemeMode.light);

    harness.settings.add(const AppSettings(themeMode: AppThemeMode.dark));
    await tester.pump();

    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode, ThemeMode.dark);
  });

  testWidgets('opens settings from the user profile gear', (tester) async {
    await registerAppTestDependencies(session: const AuthSession.signedIn('1'));
    await pumpApp(tester);

    await tester.tap(find.text('User Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Appearance'), findsOneWidget);
  });
}
