package __PACKAGE__.voice

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.os.Build
import android.os.IBinder
import android.os.PowerManager
import android.os.SystemClock
import org.json.JSONObject
import org.vosk.LibVosk
import org.vosk.LogLevel
import org.vosk.Model
import org.vosk.Recognizer
import __PACKAGE__.MainActivity
import java.io.File
import java.net.URL
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean
import java.util.zip.ZipInputStream

/**
 * Explicitly user-started microphone foreground service.
 * Audio is processed locally by Vosk; raw audio is never uploaded or persisted.
 */
class EresVoiceService : Service() {
    companion object {
        const val ACTION_START = "__PACKAGE__.voice.START"
        const val ACTION_STOP = "__PACKAGE__.voice.STOP"
        private const val CHANNEL_ID = "eres_background_voice"
        private const val NOTIFICATION_ID = 4102
        private const val MODEL_NAME = "vosk-model-small-uz-0.22"
        private const val MODEL_URL = "https://alphacephei.com/vosk/models/vosk-model-small-uz-0.22.zip"
        private const val SAMPLE_RATE = 16000
        private const val WAKE_GRAMMAR = """["hey eres", "eres"]"""

        @Volatile var running = false
            private set

        fun start(context: Context) {
            val intent = Intent(context, EresVoiceService::class.java).setAction(ACTION_START)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) context.startForegroundService(intent)
            else context.startService(intent)
        }

        fun stop(context: Context) {
            context.startService(Intent(context, EresVoiceService::class.java).setAction(ACTION_STOP))
        }
    }

    private val alive = AtomicBoolean(false)
    private val worker = Executors.newSingleThreadExecutor()
    private var audioRecord: AudioRecord? = null
    private var model: Model? = null
    private var recognizer: Recognizer? = null
    private var commandMode = false
    private var commandStartedAt = 0L
    private var wakeLock: PowerManager.WakeLock? = null
    private lateinit var notificationManager: NotificationManager

    override fun onCreate() {
        super.onCreate()
        notificationManager = getSystemService(NotificationManager::class.java)
        createNotificationChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopEngine()
            stopForegroundCompat()
            stopSelf()
            return START_NOT_STICKY
        }

        try {
            startAsForeground()
        } catch (error: Exception) {
            emit("error", "Fon ovoz xizmatini boshlashga Android ruxsat bermadi: ${error.message}")
            stopSelf()
            return START_NOT_STICKY
        }

        if (alive.compareAndSet(false, true)) {
            running = true
            emit("status", "O‘zbekcha offline model tekshirilmoqda…")
            worker.execute { initializeAndListen() }
        }
        return START_NOT_STICKY
    }

    private fun initializeAndListen() {
        try {
            val modelDir = File(filesDir, "models/$MODEL_NAME")
            if (!isModelInstalled(modelDir)) {
                emit("status", "O‘zbekcha ovoz modeli yuklanmoqda (taxminan 51 MB)…")
                downloadAndExtract(modelDir)
            }

            LibVosk.setLogLevel(LogLevel.WARNINGS)
            val loadedModel = Model(modelDir.absolutePath)
            model = loadedModel
            recognizer = Recognizer(loadedModel, SAMPLE_RATE.toFloat(), WAKE_GRAMMAR)
            emit("status", "Model tayyor. “Hey ERES” deb chaqiring.")
            updateNotification("“Hey ERES” uyg‘otuvchi so‘zi kutilmoqda")

            val minBuffer = AudioRecord.getMinBufferSize(
                SAMPLE_RATE,
                AudioFormat.CHANNEL_IN_MONO,
                AudioFormat.ENCODING_PCM_16BIT
            )
            if (minBuffer <= 0) throw IllegalStateException("AudioRecord buffer yaratilmadi")

            val recorder = AudioRecord(
                MediaRecorder.AudioSource.VOICE_RECOGNITION,
                SAMPLE_RATE,
                AudioFormat.CHANNEL_IN_MONO,
                AudioFormat.ENCODING_PCM_16BIT,
                maxOf(minBuffer * 2, 6400)
            )
            if (recorder.state != AudioRecord.STATE_INITIALIZED) {
                recorder.release()
                throw IllegalStateException("Mikrofon ochilmadi")
            }
            audioRecord = recorder
            recorder.startRecording()

            val buffer = ByteArray(3200)
            while (alive.get()) {
                val count = recorder.read(buffer, 0, buffer.size)
                if (count <= 0) continue

                if (commandMode && SystemClock.elapsedRealtime() - commandStartedAt > 15000L) {
                    switchToWakeMode()
                    emit("status", "Vaqt tugadi. “Hey ERES” kutilmoqda.")
                }

                val current = recognizer ?: continue
                if (current.acceptWaveForm(buffer, count)) {
                    val text = JSONObject(current.result).optString("text").trim()
                    if (text.isBlank()) continue

                    if (!commandMode) {
                        val normalized = text.lowercase()
                        if (normalized.contains("eres") || normalized.contains("hey")) {
                            commandMode = true
                            commandStartedAt = SystemClock.elapsedRealtime()
                            replaceRecognizer(null)
                            recognizer = Recognizer(model, SAMPLE_RATE.toFloat())
                            emit("wake", "ERES uyg‘ondi. Buyruqni ayting.")
                            updateNotification("ERES uyg‘ondi — buyruqni ayting")
                        }
                    } else {
                        saveCommand(text)
                        emit("command", text)
                        updateNotification("Buyruq qabul qilindi — ERES ilovasini oching")
                        switchToWakeMode()
                    }
                }
            }
        } catch (error: Exception) {
            if (alive.get()) {
                emit("error", error.message ?: "Ovoz xizmatida noma’lum xatolik")
                alive.set(false)
                running = false
                stopForegroundCompat()
                stopSelf()
            }
        } finally {
            runCatching { audioRecord?.stop() }
            runCatching { audioRecord?.release() }
            audioRecord = null
            runCatching { recognizer?.close() }
            recognizer = null
            runCatching { model?.close() }
            model = null
            runCatching { if (wakeLock?.isHeld == true) wakeLock?.release() }
            wakeLock = null
        }
    }

    private fun switchToWakeMode() {
        commandMode = false
        replaceRecognizer(WAKE_GRAMMAR)
        updateNotification("“Hey ERES” uyg‘otuvchi so‘zi kutilmoqda")
    }

    private fun replaceRecognizer(grammar: String?) {
        runCatching { recognizer?.close() }
        recognizer = if (grammar == null) {
            model?.let { Recognizer(it, SAMPLE_RATE.toFloat()) }
        } else {
            model?.let { Recognizer(it, SAMPLE_RATE.toFloat(), grammar) }
        }
    }

    private fun saveCommand(text: String) {
        getSharedPreferences("eres_background_voice", Context.MODE_PRIVATE)
            .edit()
            .putString("pending_command", text)
            .putLong("pending_command_at", System.currentTimeMillis())
            .apply()
    }

    private fun isModelInstalled(dir: File): Boolean =
        File(dir, "am").exists() && File(dir, "conf").exists()

    private fun downloadAndExtract(destination: File) {
        val zip = File(cacheDir, "$MODEL_NAME.zip")
        zip.parentFile?.mkdirs()
        val connection = URL(MODEL_URL).openConnection().apply {
            connectTimeout = 20000
            readTimeout = 300000
        }
        connection.getInputStream().use { input ->
            zip.outputStream().buffered().use { output ->
                val buffer = ByteArray(64 * 1024)
                while (true) {
                    if (!alive.get()) throw InterruptedException("Download stopped")
                    val read = input.read(buffer)
                    if (read < 0) break
                    output.write(buffer, 0, read)
                }
            }
        }

        destination.deleteRecursively()
        destination.mkdirs()
        try {
            ZipInputStream(zip.inputStream().buffered()).use { archive ->
                var entry = archive.nextEntry
                while (entry != null) {
                    if (!entry.isDirectory) {
                        val relative = entry.name.substringAfter('/', entry.name)
                        if (relative.isNotBlank() && !relative.startsWith("..")) {
                            val output = File(destination, relative)
                            output.parentFile?.mkdirs()
                            output.outputStream().buffered().use { archive.copyTo(it) }
                        }
                    }
                    archive.closeEntry()
                    entry = archive.nextEntry
                }
            }
        } catch (error: Exception) {
            destination.deleteRecursively()
            throw error
        } finally {
            zip.delete()
        }
        if (!isModelInstalled(destination)) throw IllegalStateException("Ovoz modeli to‘liq ochilmadi")
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "ERES fon ovozli boshqaruv",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Hey ERES uyg‘otuvchi so‘zi faol bo‘lganda ko‘rsatiladi"
                setShowBadge(false)
            }
            notificationManager.createNotificationChannel(channel)
        }
    }

    private fun startAsForeground() {
        val stopIntent = PendingIntent.getService(
            this,
            4103,
            Intent(this, EresVoiceService::class.java).setAction(ACTION_STOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val openIntent = packageManager.getLaunchIntentForPackage(packageName)
        val openPending = openIntent?.let {
            PendingIntent.getActivity(
                this, 4104, it,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION") Notification.Builder(this)
        }
        val notification = builder
            .setSmallIcon(android.R.drawable.ic_btn_speak_now)
            .setContentTitle("ERES — fon ovozli boshqaruv")
            .setContentText("O‘zbekcha offline model tayyorlanmoqda")
            .setOngoing(true)
            .setCategory(Notification.CATEGORY_SERVICE)
            .setContentIntent(openPending)
            .addAction(android.R.drawable.ic_menu_close_clear_cancel, "STOP", stopIntent)
            .build()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
        val power = getSystemService(PowerManager::class.java)
        wakeLock = power.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "ERES:BackgroundVoice").apply {
            setReferenceCounted(false)
            acquire()
        }
    }

    private fun updateNotification(message: String) {
        val stopIntent = PendingIntent.getService(
            this, 4103,
            Intent(this, EresVoiceService::class.java).setAction(ACTION_STOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION") Notification.Builder(this)
        }
        notificationManager.notify(
            NOTIFICATION_ID,
            builder.setSmallIcon(android.R.drawable.ic_btn_speak_now)
                .setContentTitle("ERES — fon ovozli boshqaruv")
                .setContentText(message)
                .setOngoing(true)
                .addAction(android.R.drawable.ic_menu_close_clear_cancel, "STOP", stopIntent)
                .build()
        )
    }

    private fun emit(type: String, message: String) {
        MainActivity.emitVoiceEvent(type, message)
    }

    private fun stopForegroundCompat() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
    }

    private fun stopEngine() {
        alive.set(false)
        running = false
        runCatching { audioRecord?.stop() }
        runCatching { if (wakeLock?.isHeld == true) wakeLock?.release() }
        wakeLock = null
        emit("stopped", "Fon tinglashi to‘xtatildi.")
    }

    override fun onDestroy() {
        stopEngine()
        worker.shutdownNow()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
