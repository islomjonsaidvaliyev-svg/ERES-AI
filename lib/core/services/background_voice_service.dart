import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

/// Bridge to the Android on-device wake-word foreground service.
/// The service is started only from a visible, explicit user action.
class BackgroundVoiceService {
  static const _methods = MethodChannel('eres/background_voice');
  static const _events = EventChannel('eres/background_voice/events');

  Stream<Map<String, dynamic>> get events => _events
      .receiveBroadcastStream()
      .where((event) => event is Map)
      .map((event) => Map<String, dynamic>.from(event as Map));

  Future<bool> start() async {
    final microphone = await Permission.microphone.request();
    if (!microphone.isGranted) {
      throw Exception('Mikrofon ruxsati berilmadi. Android Settings orqali ruxsat bering.');
    }

    final notifications = await Permission.notification.request();
    if (!notifications.isGranted) {
      throw Exception('Doimiy bildirishnoma uchun notification ruxsati kerak.');
    }

    try {
      return await _methods.invokeMethod<bool>('start') ?? false;
    } on PlatformException catch (error) {
      throw Exception(error.message ?? error.code);
    }
  }

  Future<void> stop() async {
    await _methods.invokeMethod<void>('stop');
  }

  Future<String?> takePendingCommand() async {
    try {
      return await _methods.invokeMethod<String>('takePendingCommand');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  Future<bool> isRunning() async {
    try {
      return await _methods.invokeMethod<bool>('isRunning') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
