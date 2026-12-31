package ai.eres.eres

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "ai.eres/native"
    private val microphoneRequestCode = 4102
    private val notificationRequestCode = 4103

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).setMethodCallHandler { call, result ->
            when (call.method) {
                "permissionSnapshot" -> result.success(permissionSnapshot())
                "requestMicrophone" -> {
                    if (ContextCompat.checkSelfPermission(this, Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED) {
                        result.success("granted")
                    } else {
                        ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.RECORD_AUDIO), microphoneRequestCode)
                        result.success("requested")
                    }
                }
                "startLiveIsland" -> {
                    val serviceIntent = Intent(this, EresCompanionService::class.java)
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) startForegroundService(serviceIntent) else startService(serviceIntent)
                    result.success(if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M || Settings.canDrawOverlays(this)) "started_overlay" else "started_notification_only")
                }
                "stopLiveIsland" -> {
                    val stopIntent = Intent(this, EresCompanionService::class.java).setAction(EresCompanionService.ACTION_STOP)
                    startService(stopIntent)
                    result.success("stopping")
                }
                "refreshLiveIsland" -> {
                    if (EresCompanionService.isRunning) {
                        val refreshIntent = Intent(this, EresCompanionService::class.java).setAction(EresCompanionService.ACTION_REFRESH)
                        startService(refreshIntent)
                    }
                    result.success(null)
                }
                "requestNotifications" -> {
                    if (Build.VERSION.SDK_INT < 33 ||
                        ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED) {
                        result.success("granted")
                    } else {
                        ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.POST_NOTIFICATIONS), notificationRequestCode)
                        result.success("requested")
                    }
                }
                "openOverlaySettings" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        startActivity(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:$packageName")))
                    }
                    result.success(null)
                }
                "openAppSettings" -> {
                    startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName")))
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun permissionSnapshot(): Map<String, Boolean> {
        val microphone = ContextCompat.checkSelfPermission(this, Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED
        val notifications = Build.VERSION.SDK_INT < 33 ||
            ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED
        val overlay = Build.VERSION.SDK_INT < Build.VERSION_CODES.M || Settings.canDrawOverlays(this)
        val enabledServices = Settings.Secure.getString(contentResolver, Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES).orEmpty()
        val accessibility = enabledServices.split(':').any { it.contains("$packageName/") }
        return mapOf(
            "microphone" to microphone,
            "notifications" to notifications,
            "overlay" to overlay,
            "accessibility" to accessibility,
            "liveIslandRunning" to EresCompanionService.isRunning
        )
    }
}
