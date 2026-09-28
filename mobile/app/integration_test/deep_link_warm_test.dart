import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:app/di/di.dart';
import 'package:app/features/auth/domain/entities/auth_session.dart';
import 'package:app/navigation/deep_link_source.dart';
import 'package:app/navigation/deep_links.dart';

import '../test/support/pump_app.dart';

/// Printed to the host `flutter test` log so [test_runners/deep_link_warm.sh] can fire adb/simctl.
const _deepLinkWarmReadyMarker = 'DEEP_LINK_WARM_TEST_READY';

/// Set by the host script (`--dart-define=DEEP_LINK_FROM_HOST=true`).
const _fromHost = bool.fromEnvironment('DEEP_LINK_FROM_HOST');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('warm signed-out deep link holds then opens comments after sign-in', (tester) async {
    await registerAppTestDependencies(
      session: const AuthSession.signedOut(),
      deepLinkSource: AppLinksDeepLinkSource(),
      startDeepLinks: true,
    );
    // ignore: avoid_print
    print('DEEP_LINK_WARM_TEST_PUMPING');
    await pumpApp(tester).timeout(
      const Duration(seconds: 45),
      onTimeout: () => fail('No frame within 45s (renderer may be stuck).'),
    );

    expect(find.text('Sign In'), findsWidgets);

    // Host script waits for this line, then opens mk-app:// via adb / simctl.
    // ignore: avoid_print
    print(_deepLinkWarmReadyMarker);

    const expectedPending = '/posts/12/comments';
    final deepLinks = getIt<DeepLinks>();
    final deadline = DateTime.now().add(const Duration(seconds: 60));
    while (deepLinks.pending != expectedPending && DateTime.now().isBefore(deadline)) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(
      deepLinks.pending,
      expectedPending,
      reason:
          'No deep link within 60s. Run via test_runners/deep_link_warm.sh <device-id>, '
          'not flutter test alone.',
    );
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

    expect(find.text('Comments'), findsOneWidget);
  }, skip: !_fromHost);
}
