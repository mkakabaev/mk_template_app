import 'dart:async';

import 'package:meta/meta.dart';

import 'src/platform_monitor_api.g.dart';
import 'src/platform_monitor_bridge.dart';

export 'src/platform_monitor_api.g.dart'
    show BatteryState, NativeMessage, NativePlatform, PlatformSnapshot;

class PlatformMonitor {
  PlatformMonitor() : this.withBridge(PigeonPlatformMonitorBridge());

  @visibleForTesting
  PlatformMonitor.withBridge(PlatformMonitorBridge bridge)
    : _bridge = bridge,
      snapshots = bridge.watchSnapshots() {
    _bridge.setNativeMessageHandler(_onNativeMessage);
  }

  static const Duration minimumSamplingInterval = Duration(milliseconds: 250);
  static const Duration maximumSamplingInterval = Duration(minutes: 1);

  final PlatformMonitorBridge _bridge;
  final StreamController<NativeMessage> _nativeMessages =
      StreamController<NativeMessage>.broadcast();

  /// A broadcast stream delivered through Pigeon's generated event channel.
  final Stream<PlatformSnapshot> snapshots;

  bool _isDisposed = false;

  /// Messages initiated by native code through the generated `@FlutterApi`.
  Stream<NativeMessage> get nativeMessages => _nativeMessages.stream;

  /// Polls native code once through the generated `@HostApi`.
  Future<PlatformSnapshot> getSnapshot() {
    _checkNotDisposed();
    return _bridge.getSnapshot();
  }

  /// Changes the cadence used while [snapshots] has an active listener.
  Future<void> setSamplingInterval(Duration interval) {
    _checkNotDisposed();
    if (interval < minimumSamplingInterval ||
        interval > maximumSamplingInterval) {
      throw RangeError.range(
        interval.inMilliseconds,
        minimumSamplingInterval.inMilliseconds,
        maximumSamplingInterval.inMilliseconds,
        'interval',
      );
    }
    return _bridge.setSamplingInterval(interval.inMilliseconds);
  }

  /// Asks native code to call Dart back through the generated `@FlutterApi`.
  Future<void> requestNativeCallback(String message) {
    _checkNotDisposed();
    return _bridge.requestNativeCallback(message);
  }

  Future<void> dispose() async {
    if (_isDisposed) {
      return;
    }
    _isDisposed = true;
    _bridge.setNativeMessageHandler(null);
    await _nativeMessages.close();
  }

  void _onNativeMessage(NativeMessage message) {
    if (!_isDisposed) {
      _nativeMessages.add(message);
    }
  }

  void _checkNotDisposed() {
    if (_isDisposed) {
      throw StateError('PlatformMonitor has been disposed.');
    }
  }
}
