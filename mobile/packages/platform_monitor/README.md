# platform_monitor

A learning plugin that uses [Pigeon](https://pub.dev/packages/pigeon) for
type-safe communication between Dart and Kotlin/Swift. It reports the same
`PlatformSnapshot` in two ways and demonstrates a native-initiated callback:

| Pigeon API         | Trigger                       | Delivery                           |
| ------------------ | ----------------------------- | ---------------------------------- |
| `@HostApi`         | Dart calls native             | One snapshot response              |
| `@FlutterApi`      | Native calls Dart             | One callback message               |
| `@EventChannelApi` | Dart subscribes; native emits | Snapshot stream until cancellation |

This distinction is more important than the annotation names: `HostApi` and `FlutterApi` name the side that implements the API, while `EventChannelApi`describes a subscription with zero or more results.

## Try it

```dart
final monitor = PlatformMonitor();

// Dart -> native request/reply.
final oneSnapshot = await monitor.getSnapshot();

// Native -> Dart callback.
final callback = monitor.nativeMessages.first;
await monitor.requestNativeCallback('Hello');
print((await callback).nativeReply);

// Native -> Dart stream. Listening starts the native timer; cancellation stops it.
await monitor.setSamplingInterval(const Duration(seconds: 1));
final subscription = monitor.snapshots.listen(print);

await subscription.cancel();
await monitor.dispose();
```

Run the interactive example on Android or iOS:

```bash
cd example
flutter run
```

The screen lets you poll once, request a native callback, subscribe or unsubscribe from the stream, and change its sampling interval.

## Contract and generated code

The handwritten contract is `pigeons/platform_monitor_api.dart`. It contains only declarations and shared
DTOs. Pigeon generates:

```text
lib/src/platform_monitor_api.g.dart
android/src/main/kotlin/com/kakabaev/mk_template_app/platform_monitor/PlatformMonitorApi.g.kt
ios/platform_monitor/Sources/platform_monitor/PlatformMonitorApi.g.swift
```

`pigeon.yaml` is a concise manifest of those paths. Pigeon 29 takes its executable configuration from `@ConfigurePigeon` in the input file, so the manifest and annotation must stay aligned.

Regenerate all three outputs with the pinned Pigeon version:

```bash
dart run pigeon --input pigeons/platform_monitor_api.dart
```

Generated channel names and codecs are implementation details. Always regenerate every language from the same Pigeon version; mixing versions can break serialization.

## Call flows

### Polling with `@HostApi`

```text
PlatformMonitor.getSnapshot()
  -> generated Dart HostApi
  -> BasicMessageChannel
  -> PlatformMonitorHostApi in Kotlin/Swift
  -> PlatformSnapshot response
```

The app decides when each request happens and receives exactly one result or one error.

### Callback with `@FlutterApi`

```text
requestNativeCallback("Hello")
  -> native implementation
  -> generated native FlutterApi client
  -> BasicMessageChannel
  -> Dart PlatformMonitorFlutterApi handler
  -> nativeMessages broadcast stream
```

The request method is intentionally asynchronous so native code can await
Dart's acknowledgement. In a production plugin, the same pattern could deliver
a platform authorization result or a system warning without an active event
subscription.

### Streaming with `@EventChannelApi`

```text
monitor.snapshots.listen(...)
  -> generated EventChannel
  -> native onListen
  -> immediate PlatformSnapshot + periodic samples
subscription.cancel()
  -> native onCancel
  -> timer stopped and event sink released
```

Pigeon's generated event channels stream from native to Dart. There is no
Dart-to-native `Stream` parameter; send configuration or data in the other
direction with typed `@HostApi` calls.

## Data and lifecycle

Each snapshot includes:

- OS, version, and device model
- monotonic system uptime
- wall-clock timestamp
- battery percentage when the platform reports it
- charging state

The interval is constrained to 250 ms–60 seconds on both Dart and native sides.
The native timer exists only while the event channel has a listener. Android
releases callbacks and engine references on detach; iOS invalidates its timer
when the stream is canceled or the implementation is released. Battery level
can be unavailable on simulators, represented by `null` and `unknown`.

## Checks

```bash
flutter analyze --fatal-infos
flutter test
cd example
flutter test
flutter build apk --debug
flutter build ios --simulator --debug
```
