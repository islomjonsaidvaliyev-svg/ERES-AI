package __PACKAGE__

import android.Manifest
import android.provider.AlarmClock
import android.content.Intent
import android.app.SearchManager
import android.content.pm.PackageManager
import android.net.Uri
import android.provider.ContactsContract
import android.provider.CalendarContract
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
                    "takePendingCommand" -> {
                        val prefs = getSharedPreferences("eres_background_voice", MODE_PRIVATE)
                        val text = prefs.getString("pending_command", null)
                        prefs.edit().remove("pending_command").remove("pending_command_at").apply()
                        result.success(text)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "eres/device_actions")
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "openSettings" -> {
                            val action = call.argument<String>("action")?.trim().orEmpty()
                            require(action.startsWith("android.settings.")) { "Sozlama amali noto‘g‘ri." }
                            launchIfAvailable(Intent(action))
                            result.success(true)
                        }
                        "setAlarm" -> {
                            val hour = call.argument<Int>("hour") ?: error("Soat ko‘rsatilmagan")
                            val minute = call.argument<Int>("minute") ?: 0
                            val label = call.argument<String>("label") ?: "ERES budilnik"
                            val intent = Intent(AlarmClock.ACTION_SET_ALARM).apply {
                                putExtra(AlarmClock.EXTRA_HOUR, hour)
                                putExtra(AlarmClock.EXTRA_MINUTES, minute)
                                putExtra(AlarmClock.EXTRA_MESSAGE, label)
                                putExtra(AlarmClock.EXTRA_SKIP_UI, false)
                            }
                            launchIfAvailable(intent)
                            result.success(true)
                        }
                        "searchWeb" -> {
                            val query = call.argument<String>("query")?.trim().orEmpty()
                            require(query.isNotEmpty()) { "Qidiruv matni bo‘sh." }
                            val intent = Intent(Intent.ACTION_WEB_SEARCH).putExtra(SearchManager.QUERY, query)
                            if (!canResolve(intent)) {
                                launchIfAvailable(Intent(Intent.ACTION_VIEW, Uri.parse("https://www.google.com/search?q=" + Uri.encode(query))))
                            } else {
                                launchIfAvailable(intent)
                            }
                            result.success(true)
                        }
                        "openApp" -> {
                            val packageName = call.argument<String>("packageName") ?: error("Ilova aniqlanmadi")
                            val intent = packageManager.getLaunchIntentForPackage(packageName)
                                ?: error("Bu ilova qurilmada topilmadi.")
                            launchIfAvailable(intent)
                            result.success(true)
                        }
                        "dial" -> {
                            val number = call.argument<String>("number")?.trim().orEmpty()
                            require(number.isNotEmpty()) { "Telefon raqami kiritilmagan." }
                            launchIfAvailable(Intent(Intent.ACTION_DIAL, Uri.parse("tel:" + Uri.encode(number))))
                            result.success(true)
                        }
                        "composeSms" -> {
                            val number = call.argument<String>("number")?.trim().orEmpty()
                            val body = call.argument<String>("body")?.trim().orEmpty()
                            require(number.isNotEmpty()) { "Telefon raqami kiritilmagan." }
                            val intent = Intent(Intent.ACTION_SENDTO, Uri.parse("smsto:" + Uri.encode(number)))
                                .putExtra("sms_body", body)
                            launchIfAvailable(intent)
                            result.success(true)
                        }
                        "findContacts" -> {
                            val query = call.argument<String>("query")?.trim().orEmpty()
                            require(query.isNotEmpty()) { "Kontakt nomi kiritilmagan." }
                            val matches = mutableListOf<Map<String, String>>()
                            val projection = arrayOf(
                                ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME,
                                ContactsContract.CommonDataKinds.Phone.NUMBER
                            )
                            contentResolver.query(
                                ContactsContract.CommonDataKinds.Phone.CONTENT_URI,
                                projection,
                                "${ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME} LIKE ?",
                                arrayOf("%$query%"),
                                ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME + " ASC"
                            )?.use { cursor ->
                                val nameIndex = cursor.getColumnIndex(ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME)
                                val numberIndex = cursor.getColumnIndex(ContactsContract.CommonDataKinds.Phone.NUMBER)
                                while (cursor.moveToNext()) {
                                    val name = cursor.getString(nameIndex).orEmpty()
                                    val number = cursor.getString(numberIndex).orEmpty()
                                    if (number.isNotBlank()) matches.add(mapOf("name" to name, "number" to number))
                                }
                            }
                            result.success(matches)
                        }
                        "createCalendarEvent" -> {
                            val title = call.argument<String>("title")?.trim().orEmpty()
                            val description = call.argument<String>("description")?.trim().orEmpty()
                            val begin = call.argument<Long>("beginMillis") ?: error("Boshlanish vaqti yo‘q.")
                            val end = call.argument<Long>("endMillis") ?: error("Tugash vaqti yo‘q.")
                            require(title.isNotEmpty()) { "Tadbir nomi bo‘sh." }
                            val intent = Intent(Intent.ACTION_INSERT).apply {
                                data = CalendarContract.Events.CONTENT_URI
                                putExtra(CalendarContract.Events.TITLE, title)
                                putExtra(CalendarContract.Events.DESCRIPTION, description)
                                putExtra(CalendarContract.EXTRA_EVENT_BEGIN_TIME, begin)
                                putExtra(CalendarContract.EXTRA_EVENT_END_TIME, end)
                            }
                            launchIfAvailable(intent)
                            result.success(true)
                        }
                        else -> result.notImplemented()
                    }
                } catch (error: Exception) {
                    result.error("DEVICE_ACTION_FAILED", error.message ?: "Amalni bajarib bo‘lmadi.", null)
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

    private fun canResolve(intent: Intent): Boolean =
        intent.resolveActivity(packageManager) != null

    private fun launchIfAvailable(intent: Intent) {
        if (!canResolve(intent)) error("Bu amal uchun mos Android ilovasi topilmadi.")
        startActivity(intent)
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
            android.os.Handler(android.os.Looper.getMainLooper()).post(action)
        }
    }
}
