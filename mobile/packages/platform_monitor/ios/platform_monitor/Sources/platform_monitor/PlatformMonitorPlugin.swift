import Flutter
import UIKit

public final class PlatformMonitorPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let implementation = PlatformMonitorImplementation(messenger: registrar.messenger())
    PlatformMonitorHostApiSetup.setUp(
      binaryMessenger: registrar.messenger(),
      api: implementation
    )
    WatchSnapshotsStreamHandler.register(
      with: registrar.messenger(),
      streamHandler: implementation
    )
  }
}

private final class PlatformMonitorImplementation: WatchSnapshotsStreamHandler, PlatformMonitorHostApi {
  private static let minimumIntervalMillis: Int64 = 250
  private static let maximumIntervalMillis: Int64 = 60_000

  private let flutterApi: PlatformMonitorFlutterApi
  private var eventSink: PigeonEventSink<PlatformSnapshot>?
  private var timer: Timer?
  private var samplingInterval: TimeInterval = 1

  init(messenger: FlutterBinaryMessenger) {
    flutterApi = PlatformMonitorFlutterApi(binaryMessenger: messenger)
    super.init()
    UIDevice.current.isBatteryMonitoringEnabled = true
  }

  deinit {
    stopSampling()
    UIDevice.current.isBatteryMonitoringEnabled = false
  }

  func getSnapshot() throws -> PlatformSnapshot {
    let device = UIDevice.current
    let batteryLevel =
      device.batteryLevel >= 0
      ? Int64((device.batteryLevel * 100).rounded())
      : nil

    return PlatformSnapshot(
      platform: .ios,
      osVersion: device.systemVersion,
      deviceModel: device.model,
      uptimeMillis: Int64(ProcessInfo.processInfo.systemUptime * 1_000),
      timestampMillis: Int64(Date().timeIntervalSince1970 * 1_000),
      batteryLevelPercent: batteryLevel,
      batteryState: mapBatteryState(device.batteryState)
    )
  }

  func setSamplingInterval(intervalMillis: Int64) throws {
    guard
      intervalMillis >= Self.minimumIntervalMillis,
      intervalMillis <= Self.maximumIntervalMillis
    else {
      throw NSError(
        domain: "PlatformMonitor",
        code: 1,
        userInfo: [
          NSLocalizedDescriptionKey:
            "Sampling interval must be between \(Self.minimumIntervalMillis) and \(Self.maximumIntervalMillis) ms."
        ]
      )
    }

    samplingInterval = TimeInterval(intervalMillis) / 1_000
    if eventSink != nil {
      scheduleTimer(fireImmediately: false)
    }
  }

  func requestNativeCallback(message: String) async throws {
    let callback = NativeMessage(
      originalMessage: message,
      nativeReply: "iOS received: \(message)",
      timestampMillis: Int64(Date().timeIntervalSince1970 * 1_000)
    )
    try await flutterApi.onNativeMessage(message: callback)
  }

  override func onListen(
    withArguments arguments: Any?,
    sink: PigeonEventSink<PlatformSnapshot>
  ) {
    eventSink = sink
    scheduleTimer(fireImmediately: true)
  }

  override func onCancel(withArguments arguments: Any?) {
    stopSampling()
  }

  private func scheduleTimer(fireImmediately: Bool) {
    timer?.invalidate()

    if fireImmediately {
      emitSnapshot()
    }
    guard eventSink != nil else { return }

    let timer = Timer(timeInterval: samplingInterval, repeats: true) { [weak self] _ in
      self?.emitSnapshot()
    }
    self.timer = timer
    RunLoop.main.add(timer, forMode: .common)
  }

  private func emitSnapshot() {
    do {
      eventSink?.success(try getSnapshot())
    } catch {
      eventSink?.error(
        code: "snapshot_error",
        message: error.localizedDescription,
        details: nil
      )
      stopSampling()
    }
  }

  private func stopSampling() {
    timer?.invalidate()
    timer = nil
    eventSink = nil
  }

  private func mapBatteryState(_ state: UIDevice.BatteryState) -> BatteryState {
    switch state {
    case .unplugged:
      return .unplugged
    case .charging:
      return .charging
    case .full:
      return .full
    case .unknown:
      return .unknown
    default:
      return .unknown
    }
  }
}
