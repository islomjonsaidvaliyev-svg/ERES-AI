package ai.eres.eres

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class MainActivity : FlutterActivity(), RecognitionListener, TextToSpeech.OnInitListener {
    private val channelName = "ai.eres/native"
    private val voiceEvents = "ai.eres/voice_events"
    private val microphoneRequestCode = 4102
    private val notificationRequestCode = 4103
    private var speechRecognizer: SpeechRecognizer? = null
    private var voiceEventSink: EventChannel.EventSink? = null
    private var textToSpeech: TextToSpeech? = null
    private var ttsReady = false
    private var ttsUzbekAvailable = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, voiceEvents).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) { voiceEventSink = events }
                override fun onCancel(arguments: Any?) { voiceEventSink = null }
            }
        )
        textToSpeech = TextToSpeech(this, this)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).setMethodCallHandler { call, result ->
            when (call.method) {
                "permissionSnapshot" -> result.success(permissionSnapshot())
                "requestMicrophone" -> {
                    if (hasMicrophonePermission()) result.success("granted")
                    else {
                        ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.RECORD_AUDIO), microphoneRequestCode)
                        result.success("requested")
                    }
                }
                "startSpeechRecognition" -> startSpeechRecognition(result)
                "stopSpeechRecognition" -> {
                    speechRecognizer?.cancel()
                    result.success("stopped")
                }
                "speakText" -> {
                    val text = call.argument<String>("text").orEmpty()
                    if (!ttsReady) result.success("tts_not_ready")
                    else if (!ttsUzbekAvailable) result.success("uzbek_voice_unavailable")
                    else if (text.isBlank()) result.success("empty_text")
                    else {
                        val status = textToSpeech?.speak(text, TextToSpeech.QUEUE_FLUSH, null, "eres-${System.currentTimeMillis()}")
                        result.success(if (status == TextToSpeech.SUCCESS) "speaking" else "error")
                    }
                }
                "stopSpeaking" -> { textToSpeech?.stop(); result.success("stopped") }
                "voiceAvailability" -> result.success(mapOf(
                    "recognizerAvailable" to SpeechRecognizer.isRecognitionAvailable(this),
                    "ttsReady" to ttsReady,
                    "uzbekTtsAvailable" to ttsUzbekAvailable
                ))
                "startLiveIsland" -> {
                    val serviceIntent = Intent(this, EresCompanionService::class.java)
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) startForegroundService(serviceIntent) else startService(serviceIntent)
                    result.success(if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M || Settings.canDrawOverlays(this)) "started_overlay" else "started_notification_only")
                }
                "stopLiveIsland" -> {
                    startService(Intent(this, EresCompanionService::class.java).setAction(EresCompanionService.ACTION_STOP))
                    result.success("stopping")
                }
                "refreshLiveIsland" -> {
                    if (EresCompanionService.isRunning) startService(Intent(this, EresCompanionService::class.java).setAction(EresCompanionService.ACTION_REFRESH))
                    result.success(null)
                }
                "updateLiveIslandStatus" -> {
                    if (EresCompanionService.isRunning) {
                        val status = call.argument<String>("status") ?: "Tayyor"
                        val update = Intent(this, EresCompanionService::class.java)
                            .setAction(EresCompanionService.ACTION_UPDATE)
                            .putExtra(EresCompanionService.EXTRA_STATUS, status)
                        startService(update)
                    }
                    result.success(null)
                }
                "requestNotifications" -> {
                    if (Build.VERSION.SDK_INT < 33 || ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED) result.success("granted")
                    else {
                        ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.POST_NOTIFICATIONS), notificationRequestCode)
                        result.success("requested")
                    }
                }
                "openOverlaySettings" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) startActivity(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:$packageName")))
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

    private fun hasMicrophonePermission() =
        ContextCompat.checkSelfPermission(this, Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED

    private fun startSpeechRecognition(result: MethodChannel.Result) {
        if (!hasMicrophonePermission()) { result.success("microphone_permission_required"); return }
        if (!SpeechRecognizer.isRecognitionAvailable(this)) { result.success("recognizer_unavailable"); return }
        try {
            speechRecognizer?.destroy()
            speechRecognizer = SpeechRecognizer.createSpeechRecognizer(this).also { it.setRecognitionListener(this) }
            val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
                putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
                putExtra(RecognizerIntent.EXTRA_LANGUAGE, "uz-UZ")
                putExtra(RecognizerIntent.EXTRA_LANGUAGE_PREFERENCE, "uz-UZ")
                putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true)
                putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 3)
                putExtra(RecognizerIntent.EXTRA_CALLING_PACKAGE, packageName)
            }
            speechRecognizer?.startListening(intent)
            result.success("listening")
        } catch (error: Exception) {
            voiceEventSink?.success(mapOf("type" to "error", "message" to (error.message ?: "Speech recognition error")))
            result.success("error")
        }
    }

    override fun onInit(status: Int) {
        ttsReady = status == TextToSpeech.SUCCESS
        if (ttsReady) {
            val locale = Locale("uz", "UZ")
            val availability = textToSpeech?.isLanguageAvailable(locale) ?: TextToSpeech.LANG_NOT_SUPPORTED
            ttsUzbekAvailable = availability >= TextToSpeech.LANG_AVAILABLE
            if (ttsUzbekAvailable) textToSpeech?.language = locale
            textToSpeech?.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
                override fun onStart(utteranceId: String?) { voiceEventSink?.success(mapOf("type" to "tts_start")) }
                override fun onDone(utteranceId: String?) { voiceEventSink?.success(mapOf("type" to "tts_done")) }
                @Deprecated("Deprecated in Java")
                override fun onError(utteranceId: String?) { voiceEventSink?.success(mapOf("type" to "tts_error")) }
            })
        }
    }

    override fun onReadyForSpeech(params: Bundle?) { voiceEventSink?.success(mapOf("type" to "ready")) }
    override fun onBeginningOfSpeech() { voiceEventSink?.success(mapOf("type" to "speech_start")) }
    override fun onRmsChanged(rmsdB: Float) { voiceEventSink?.success(mapOf("type" to "level", "value" to rmsdB)) }
    override fun onBufferReceived(buffer: ByteArray?) {}
    override fun onEndOfSpeech() { voiceEventSink?.success(mapOf("type" to "speech_end")) }
    override fun onError(error: Int) {
        voiceEventSink?.success(mapOf("type" to "error", "code" to error, "message" to speechError(error)))
    }
    override fun onResults(results: Bundle?) {
        val matches = results?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
        voiceEventSink?.success(mapOf("type" to "final", "text" to (matches?.firstOrNull() ?: "")))
    }
    override fun onPartialResults(partialResults: Bundle?) {
        val matches = partialResults?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
        voiceEventSink?.success(mapOf("type" to "partial", "text" to (matches?.firstOrNull() ?: "")))
    }
    override fun onEvent(eventType: Int, params: Bundle?) {}

    private fun speechError(code: Int) = when (code) {
        SpeechRecognizer.ERROR_AUDIO -> "Audio yozib olish xatosi"
        SpeechRecognizer.ERROR_CLIENT -> "Nutq xizmati bekor qilindi"
        SpeechRecognizer.ERROR_INSUFFICIENT_PERMISSIONS -> "Mikrofon ruxsati yetarli emas"
        SpeechRecognizer.ERROR_NETWORK, SpeechRecognizer.ERROR_NETWORK_TIMEOUT -> "Nutq xizmati tarmoq xatosi"
        SpeechRecognizer.ERROR_NO_MATCH -> "Nutq aniqlanmadi"
        SpeechRecognizer.ERROR_RECOGNIZER_BUSY -> "Nutq xizmati band"
        SpeechRecognizer.ERROR_SERVER -> "Nutq serveri xatosi"
        SpeechRecognizer.ERROR_SPEECH_TIMEOUT -> "Ovoz aniqlanmadi"
        else -> "Nutqni aniqlash xatosi ($code)"
    }

    private fun permissionSnapshot(): Map<String, Boolean> {
        val notifications = Build.VERSION.SDK_INT < 33 || ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED
        val overlay = Build.VERSION.SDK_INT < Build.VERSION_CODES.M || Settings.canDrawOverlays(this)
        val enabledServices = Settings.Secure.getString(contentResolver, Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES).orEmpty()
        return mapOf(
            "microphone" to hasMicrophonePermission(),
            "notifications" to notifications,
            "overlay" to overlay,
            "accessibility" to enabledServices.split(':').any { it.contains("$packageName/") },
            "liveIslandRunning" to EresCompanionService.isRunning
        )
    }

    override fun onDestroy() {
        speechRecognizer?.destroy()
        speechRecognizer = null
        textToSpeech?.stop()
        textToSpeech?.shutdown()
        textToSpeech = null
        super.onDestroy()
    }
}
