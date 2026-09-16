// This is a basic Flutter integration test.
//
// Since integration tests run in a full Flutter application, they can interact
// with the host side of a plugin implementation, unlike Dart unit tests.
//
// For more information about Flutter integration tests, please see
// https://flutter.dev/to/integration-testing

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:platform_monitor/platform_monitor.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('polls, calls back, and streams typed native data', (
    tester,
  ) async {
    final PlatformMonitor plugin = PlatformMonitor();
    addTearDown(plugin.dispose);

    final snapshot = await plugin.getSnapshot();
    expect(snapshot.osVersion, isNotEmpty);
    expect(snapshot.deviceModel, isNotEmpty);
    expect(snapshot.uptimeMillis, greaterThan(0));

    final callback = plugin.nativeMessages.first;
    await plugin.requestNativeCallback('integration test');
    expect((await callback).originalMessage, 'integration test');

    await plugin.setSamplingInterval(const Duration(milliseconds: 500));
    final streamed = await plugin.snapshots.first.timeout(
      const Duration(seconds: 5),
    );
    expect(streamed.platform, snapshot.platform);
  });
}
