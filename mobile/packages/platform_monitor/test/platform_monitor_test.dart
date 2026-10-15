import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:platform_monitor/platform_monitor.dart';
import 'package:platform_monitor/src/platform_monitor_bridge.dart';

final _snapshot = PlatformSnapshot(
  platform: NativePlatform.android,
  osVersion: '16',
  deviceModel: 'Test device',
  uptimeMillis: 123,
  timestampMillis: 456,
  batteryLevelPercent: 80,
  batteryState: BatteryState.charging,
);

void main() {
  test('polls a snapshot through the bridge', () async {
    final bridge = _FakeBridge();
    final monitor = PlatformMonitor.withBridge(bridge);

    expect(await monitor.getSnapshot(), same(_snapshot));
    expect(bridge.snapshotRequests, 1);

    await monitor.dispose();
    await bridge.close();
  });

  test('validates and forwards sampling intervals', () async {
    final bridge = _FakeBridge();
    final monitor = PlatformMonitor.withBridge(bridge);

    await monitor.setSamplingInterval(const Duration(milliseconds: 500));
    expect(bridge.intervalMillis, 500);
    expect(() => monitor.setSamplingInterval(const Duration(milliseconds: 100)), throwsRangeError);

    await monitor.dispose();
    await bridge.close();
  });

  test('forwards native callbacks to a broadcast stream', () async {
    final bridge = _FakeBridge();
    final monitor = PlatformMonitor.withBridge(bridge);
    final message = NativeMessage(originalMessage: 'ping', nativeReply: 'Android received: ping', timestampMillis: 1);

    final expectation = expectLater(monitor.nativeMessages, emits(message));
    bridge.emitMessage(message);
    await expectation;

    await monitor.requestNativeCallback('ping');
    expect(bridge.requestedMessage, 'ping');
    await monitor.dispose();
    expect(bridge.handler, isNull);
    await bridge.close();
  });

  test('exposes one shared snapshot stream and rejects work after dispose', () async {
    final bridge = _FakeBridge();
    final monitor = PlatformMonitor.withBridge(bridge);

    expect(monitor.snapshots, same(monitor.snapshots));
    expect(bridge.watchRequests, 1);
    await monitor.dispose();
    expect(monitor.getSnapshot, throwsStateError);
    await bridge.close();
  });
}

class _FakeBridge implements PlatformMonitorBridge {
  final _snapshots = StreamController<PlatformSnapshot>.broadcast();

  int snapshotRequests = 0;
  int watchRequests = 0;
  int? intervalMillis;
  String? requestedMessage;
  NativeMessageHandler? handler;

  Stream<PlatformSnapshot> get snapshots => _snapshots.stream;

  Future<void> close() => _snapshots.close();

  @override
  Future<PlatformSnapshot> getSnapshot() async {
    snapshotRequests += 1;
    return _snapshot;
  }

  @override
  Future<void> requestNativeCallback(String message) async {
    requestedMessage = message;
  }

  @override
  Future<void> setSamplingInterval(int intervalMillis) async {
    this.intervalMillis = intervalMillis;
  }

  @override
  void setNativeMessageHandler(NativeMessageHandler? handler) {
    this.handler = handler;
  }

  @override
  Stream<PlatformSnapshot> watchSnapshots() {
    watchRequests += 1;
    return snapshots;
  }

  void emitMessage(NativeMessage message) => handler?.call(message);
}
