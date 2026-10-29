import 'package:app_runtime/app_runtime.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('resumed fires when the app returns to the foreground', () async {
    final runtime = AppRuntime.forTest(documentsDirectoryPath: '/tmp');
    addTearDown(runtime.dispose);

    final events = <void>[];
    final sub = runtime.resumed.listen(events.add);
    addTearDown(sub.cancel);

    runtime.didChangeAppLifecycleState(AppLifecycleState.paused);
    runtime.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await Future<void>.delayed(Duration.zero);

    expect(events, hasLength(1));
  });

  test('paused alone does not emit resumed', () async {
    final runtime = AppRuntime.forTest(documentsDirectoryPath: '/tmp');
    addTearDown(runtime.dispose);

    final events = <void>[];
    final sub = runtime.resumed.listen(events.add);
    addTearDown(sub.cancel);

    runtime.didChangeAppLifecycleState(AppLifecycleState.paused);
    await Future<void>.delayed(Duration.zero);

    expect(events, isEmpty);
  });
}
