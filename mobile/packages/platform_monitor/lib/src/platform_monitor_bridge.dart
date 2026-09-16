import 'package:flutter/services.dart';

import 'platform_monitor_api.g.dart';

Stream<PlatformSnapshot> _openSnapshotStream() => watchSnapshots();

typedef NativeMessageHandler = void Function(NativeMessage message);

abstract interface class PlatformMonitorBridge {
  Future<PlatformSnapshot> getSnapshot();

  Future<void> setSamplingInterval(int intervalMillis);

  Future<void> requestNativeCallback(String message);

  Stream<PlatformSnapshot> watchSnapshots();

  void setNativeMessageHandler(NativeMessageHandler? handler);
}

class PigeonPlatformMonitorBridge implements PlatformMonitorBridge {
  PigeonPlatformMonitorBridge({BinaryMessenger? binaryMessenger})
    : _binaryMessenger = binaryMessenger,
      _hostApi = PlatformMonitorHostApi(binaryMessenger: binaryMessenger);

  final BinaryMessenger? _binaryMessenger;
  final PlatformMonitorHostApi _hostApi;

  @override
  Future<PlatformSnapshot> getSnapshot() => _hostApi.getSnapshot();

  @override
  Future<void> setSamplingInterval(int intervalMillis) =>
      _hostApi.setSamplingInterval(intervalMillis);

  @override
  Future<void> requestNativeCallback(String message) =>
      _hostApi.requestNativeCallback(message);

  @override
  Stream<PlatformSnapshot> watchSnapshots() => _openSnapshotStream();

  @override
  void setNativeMessageHandler(NativeMessageHandler? handler) {
    PlatformMonitorFlutterApi.setUp(
      handler == null ? null : _PlatformMonitorFlutterApi(handler),
      binaryMessenger: _binaryMessenger,
    );
  }
}

class _PlatformMonitorFlutterApi extends PlatformMonitorFlutterApi {
  _PlatformMonitorFlutterApi(this._handler);

  final NativeMessageHandler _handler;

  @override
  void onNativeMessage(NativeMessage message) => _handler(message);
}
