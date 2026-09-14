import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/auth/domain/entities/auth_session.dart';

import 'support/pump_app.dart';

void main() {
  testWidgets('signed-out session lands on sign-in after launch', (tester) async {
    await registerAppTestDependencies(session: const AuthSession.signedOut());
    await pumpApp(tester);

    expect(find.text('Sign In'), findsWidgets);
    expect(find.text('Posts'), findsNothing);
  });

  testWidgets('signed-in session lands on posts after launch', (tester) async {
    await registerAppTestDependencies(session: const AuthSession.signedIn());
    await pumpApp(tester);

    expect(find.text('Posts'), findsWidgets);
    expect(find.text('Sample post'), findsOneWidget);
    expect(find.text('Sign In'), findsNothing);
  });
}
