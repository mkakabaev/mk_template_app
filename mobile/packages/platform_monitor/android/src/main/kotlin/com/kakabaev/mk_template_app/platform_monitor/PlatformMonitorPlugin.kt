package com.kakabaev.mk_template_app.platform_monitor

import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.BatteryManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.BinaryMessenger

/** Pigeon host API and event stream implementation for Android. */
class PlatformMonitorPlugin :
    WatchSnapshotsStreamHandler(),
    PlatformMonitorHostApi,
    FlutterPlugin {
    private val handler by lazy { Handler(Looper.getMainLooper()) }
    private var context: Context? = null
    private var messenger: BinaryMessenger? = null
    private var flutterApi: PlatformMonitorFlutterApi? = null
    private var eventSink: PigeonEventSink<PlatformSnapshot>? = null
    private var samplingIntervalMillis = DEFAULT_INTERVAL_MILLIS

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        context = flutterPluginBinding.applicationContext
        messenger = flutterPluginBinding.binaryMessenger
        flutterApi = PlatformMonitorFlutterApi(flutterPluginBinding.binaryMessenger)
        PlatformMonitorHostApi.setUp(flutterPluginBinding.binaryMessenger, this)
        register(flutterPluginBinding.binaryMessenger, this)
    }

    override fun getSnapshot(): PlatformSnapshot {
        val appContext = checkNotNull(context) { "PlatformMonitor is detached from the engine." }
        val batteryIntent =
            appContext.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        val level = batteryIntent?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
        val scale = batteryIntent?.getIntExtra(BatteryManager.EXTRA_SCALE, -1) ?: -1
        val percentage =
            if (level >= 0 && scale > 0) {
                (level * 100L / scale).coerceIn(0L, 100L)
            } else {
                null
            }

        return PlatformSnapshot(
            platform = NativePlatform.ANDROID,
            osVersion = Build.VERSION.RELEASE,
            deviceModel = listOf(Build.MANUFACTURER, Build.MODEL).distinct().joinToString(" "),
            uptimeMillis = SystemClock.elapsedRealtime(),
            timestampMillis = System.currentTimeMillis(),
            batteryLevelPercent = percentage,
            batteryState = batteryIntent.toBatteryState(),
        )
    }

    override fun setSamplingInterval(intervalMillis: Long) {
        require(intervalMillis in MIN_INTERVAL_MILLIS..MAX_INTERVAL_MILLIS) {
            "Sampling interval must be between $MIN_INTERVAL_MILLIS and $MAX_INTERVAL_MILLIS ms."
        }
        samplingIntervalMillis = intervalMillis
        if (eventSink != null) {
            scheduleNextSample(immediate = false)
        }
    }

    override suspend fun requestNativeCallback(message: String) {
        val api = checkNotNull(flutterApi) { "PlatformMonitor is detached from the engine." }
        api.onNativeMessage(
            NativeMessage(
                originalMessage = message,
                nativeReply = "Android received: $message",
                timestampMillis = System.currentTimeMillis(),
            ),
        )
    }

    override fun onListen(
        p0: Any?,
        sink: PigeonEventSink<PlatformSnapshot>,
    ) {
        eventSink = sink
        scheduleNextSample(immediate = true)
    }

    override fun onCancel(p0: Any?) {
        stopSampling()
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        stopSampling()
        messenger?.let { PlatformMonitorHostApi.setUp(it, null) }
        flutterApi = null
        messenger = null
        context = null
    }

    private fun scheduleNextSample(immediate: Boolean) {
        handler.removeCallbacksAndMessages(SAMPLE_TOKEN)
        handler.postAtTime(
            {
                val sink = eventSink ?: return@postAtTime
                runCatching(::getSnapshot)
                    .onSuccess(sink::success)
                    .onFailure {
                        sink.error("snapshot_error", it.message, null)
                        stopSampling()
                    }
                if (eventSink != null) {
                    scheduleNextSample(immediate = false)
                }
            },
            SAMPLE_TOKEN,
            SystemClock.uptimeMillis() + if (immediate) 0L else samplingIntervalMillis,
        )
    }

    private fun stopSampling() {
        handler.removeCallbacksAndMessages(SAMPLE_TOKEN)
        eventSink = null
    }

    private fun Intent?.toBatteryState(): BatteryState {
        return when (this?.getIntExtra(BatteryManager.EXTRA_STATUS, -1)) {
            BatteryManager.BATTERY_STATUS_CHARGING -> BatteryState.CHARGING
            BatteryManager.BATTERY_STATUS_FULL -> BatteryState.FULL
            BatteryManager.BATTERY_STATUS_DISCHARGING,
            BatteryManager.BATTERY_STATUS_NOT_CHARGING,
            -> BatteryState.UNPLUGGED
            else -> BatteryState.UNKNOWN
        }
    }

    private companion object {
        const val MIN_INTERVAL_MILLIS = 250L
        const val MAX_INTERVAL_MILLIS = 60_000L
        const val DEFAULT_INTERVAL_MILLIS = 1_000L
        val SAMPLE_TOKEN = Any()
    }
}
