import 'dart:async';

import 'package:record/record.dart';
import 'package:whisper_ggml/whisper_ggml.dart';

class EresOfflineVoiceService {
  EresOfflineVoiceService({
    AudioRecorder? recorder,
    WhisperController? controller,
  })  : _recorder = recorder ?? AudioRecorder(),
        _controller = controller ?? WhisperController();

  final AudioRecorder _recorder;
  final WhisperController _controller;
  WhisperLiveSession? _session;
  StreamSubscription<String>? _partials;
  bool _modelReady = false;
  bool _recording = false;

  bool get isModelReady => _modelReady;
  bool get isRecording => _recording;

  Future<void> prepareModel({void Function(double progress)? onProgress}) async {
    if (_modelReady) return;
    await _controller.downloadModel(
      WhisperModel.base,
      onProgress: onProgress,
    );
    _modelReady = true;
  }

  Future<void> start({
    required void Function(String text) onPartial,
  }) async {
    if (_recording) return;
    if (!_modelReady) {
      throw const EresVoiceException('Ovoz modeli hali yuklanmagan.');
    }
    if (!await _recorder.hasPermission()) {
      throw const EresVoiceException('Mikrofon ruxsati berilmadi.');
    }

    final pcm = await _recorder.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: 16000,
        numChannels: 1,
        autoGain: true,
        echoCancel: true,
        noiseSuppress: true,
      ),
    );

    try {
      final session = await _controller.transcribeLive(
        model: WhisperModel.base,
        pcm16Stream: pcm,
        lang: 'uz',
        initialPrompt:
            'O‘zbek tilida lotin yozuvida javob ber. ERES, sun’iy intellekt, '
            'Android, Flutter, Termux, GitHub, API, Local AI, Cloud AI, '
            'Live Island, ilova, ovozli yordamchi kabi atamalarni to‘g‘ri yoz.',
        suppressNonSpeechTokens: true,
        keepModelLoaded: true,
      );
      _session = session;
      _partials = session.partials.listen(
        (text) {
          if (text.trim().isNotEmpty) onPartial(text.trim());
        },
      );
      _recording = true;
    } catch (_) {
      await _recorder.stop();
      rethrow;
    }
  }

  Future<String> stop() async {
    if (!_recording) return '';
    await _recorder.stop();
    _recording = false;
    await _partials?.cancel();
    _partials = null;
    final session = _session;
    _session = null;
    if (session == null) return '';
    return (await session.stop()).trim();
  }

  Future<void> dispose() async {
    if (_recording) {
      try {
        await _recorder.stop();
        await _session?.stop();
      } catch (_) {
        // Best-effort cleanup during page disposal.
      }
    }
    _recording = false;
    await _partials?.cancel();
    _partials = null;
    _session = null;
    await _controller.releaseModel();
    await _recorder.dispose();
  }
}

class EresVoiceException implements Exception {
  const EresVoiceException(this.message);
  final String message;
  @override
  String toString() => message;
}
