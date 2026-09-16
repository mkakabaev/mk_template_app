// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:platform_monitor_example/main.dart';

void main() {
  testWidgets('shows all three Pigeon communication patterns', (tester) async {
    await tester.pumpWidget(const PlatformMonitorExample());
    await tester.pump();

    expect(find.text('@HostApi — Dart triggers native'), findsOneWidget);
    expect(find.text('@FlutterApi — native triggers Dart'), findsOneWidget);
    expect(
      find.text('@EventChannelApi — native streams to Dart'),
      findsOneWidget,
    );
    expect(find.text('Poll one snapshot'), findsOneWidget);
    expect(find.text('Request native callback'), findsOneWidget);
    expect(find.text('Subscribe'), findsOneWidget);
  });
}
