import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Device speech services for short, user-started voice sessions.
/// Recognition availability and language support depend on Android's speech service.
class VoiceService {
  VoiceService({SpeechToText? speech, FlutterTts? tts})
      : _speech = speech ?? SpeechToText(),
        _tts = tts ?? FlutterTts();

  final SpeechToText _speech;
  final FlutterTts _tts;

  bool _initialized = false;
  Future<bool>? _initialization;

  bool get isListening => _speech.isListening;

  /// Shares one initialization operation between concurrent callers.
  ///
  /// This avoids racing multiple permission/service initialization requests
  /// when the chat screen and voice controls become active together.
  Future<bool> initialize({
    void Function(String status)? onStatus,
    void Function(String message)? onError,
  }) async {
    if (_initialized) return true;

    final pending = _initialization;
    if (pending != null) return pending;

    final operation = _speech.initialize(
      onStatus: onStatus,
      onError: (error) => onError?.call(error.errorMsg),
    );
    _initialization = operation;

    try {
      final available = await operation;
      _initialized = available;
      return available;
    } finally {
      if (identical(_initialization, operation)) {
        _initialization = null;
      }
    }
  }

  Future<void> startListening({
    required void Function(String words, bool isFinal) onResult,
    String? localeId,
  }) async {
    if (!_initialized) {
      throw StateError('Ovoz tanish xizmati ishga tushmagan.');
    }
    if (_speech.isListening) return;

    await _speech.listen(
      onResult: (SpeechRecognitionResult result) {
        onResult(result.recognizedWords, result.finalResult);
      },
      listenOptions: SpeechListenOptions(
        listenMode: ListenMode.dictation,
        partialResults: true,
        cancelOnError: true,
        autoPunctuation: true,
        localeId: localeId,
        listenFor: const Duration(seconds: 45),
      ),
    );
  }

  Future<void> stopListening() => _speech.stop();

  Future<void> speak(String text) async {
    final value = text.trim();
    if (value.isEmpty) return;

    // Replace an unfinished utterance instead of allowing overlapping speech.
    await _tts.stop();
    await _tts.setSpeechRate(0.48);
    await _tts.setVolume(1);
    await _tts.setPitch(1);
    await _tts.speak(value);
  }

  Future<void> stopSpeaking() => _tts.stop();

  Future<void> dispose() async {
    _initialized = false;
    await _speech.cancel();
    await _tts.stop();
  }
}
