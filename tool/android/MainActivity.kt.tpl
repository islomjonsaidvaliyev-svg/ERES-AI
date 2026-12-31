package __PACKAGE__

import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import __PACKAGE__.voice.EresVoiceService

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "eres/background_voice")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "start" -> {
                        val microphoneGranted = Build.VERSION.SDK_INT < 23 || checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED
                        val notificationsGranted = Build.VERSION.SDK_INT < 33 ||
                            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED
                        if (!microphoneGranted) {
                            result.error("MIC_PERMISSION", "Mikrofon ruxsati berilmagan.", null)
                        } else if (!notificationsGranted) {
                            result.error("NOTIFICATION_PERMISSION", "Bildirishnoma ruxsati berilmagan.", null)
                        } else {
                            try {
                                EresVoiceService.start(this)
                                result.success(true)
                            } catch (error: Exception) {
                                result.error("SERVICE_START_FAILED", error.message, null)
                            }
                        }
                    }
                    "stop" -> {
                        EresVoiceService.stop(this)
                        result.success(null)
                    }
                    "isRunning" -> result.success(EresVoiceService.running)
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "eres/background_voice/events")
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    voiceEventSink = events
                }
                override fun onCancel(arguments: Any?) {
                    voiceEventSink = null
                }
            })
    }

    companion object {
        @Volatile private var voiceEventSink: EventChannel.EventSink? = null

        fun emitVoiceEvent(type: String, message: String) {
            val payload = if (type == "command") {
                mapOf("type" to type, "text" to message)
            } else {
                mapOf("type" to type, "message" to message)
            }
            runOnMainThread { voiceEventSink?.success(payload) }
        }

        private fun runOnMainThread(action: () -> Unit) {
            // EventChannel's sink is consumed on the platform main thread.
            android.os.Handler(android.os.Looper.getMainLooper()).post(action)
        }
    }
}
