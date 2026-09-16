import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/platform_monitor_api.g.dart',
    dartPackageName: 'platform_monitor',
    kotlinOut:
        'android/src/main/kotlin/com/kakabaev/mk_template_app/platform_monitor/PlatformMonitorApi.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'com.kakabaev.mk_template_app.platform_monitor',
    ),
    swiftOut: 'ios/platform_monitor/Sources/platform_monitor/PlatformMonitorApi.g.swift',
  ),
)
enum NativePlatform { android, ios }

enum BatteryState { unknown, unplugged, charging, full }

class PlatformSnapshot {
  PlatformSnapshot({
    required this.platform,
    required this.osVersion,
    required this.deviceModel,
    required this.uptimeMillis,
    required this.timestampMillis,
    required this.batteryLevelPercent,
    required this.batteryState,
  });

  NativePlatform platform;
  String osVersion;
  String deviceModel;
  int uptimeMillis;
  int timestampMillis;
  int? batteryLevelPercent;
  BatteryState batteryState;
}

class NativeMessage {
  NativeMessage({
    required this.originalMessage,
    required this.nativeReply,
    required this.timestampMillis,
  });

  String originalMessage;
  String nativeReply;
  int timestampMillis;
}

@HostApi()
abstract class PlatformMonitorHostApi {
  PlatformSnapshot getSnapshot();

  void setSamplingInterval(int intervalMillis);

  @async
  void requestNativeCallback(String message);
}

@FlutterApi()
abstract class PlatformMonitorFlutterApi {
  void onNativeMessage(NativeMessage message);
}

@EventChannelApi()
abstract class PlatformMonitorEventApi {
  PlatformSnapshot watchSnapshots();
}
