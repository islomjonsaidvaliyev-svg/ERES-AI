import 'package:flutter/services.dart';

class EresNativeBridge {
  static const MethodChannel _channel = MethodChannel('ai.eres/native');
  static const EventChannel _voiceEvents = EventChannel('ai.eres/voice_events');

  static Stream<Map<String, dynamic>> get voiceEvents =>
      _voiceEvents.receiveBroadcastStream().map((event) => Map<String, dynamic>.from(event as Map));

  static Future<Map<String, dynamic>> permissionSnapshot() async {
    try {
      return await _channel.invokeMapMethod<String, dynamic>('permissionSnapshot') ?? const {};
    } on MissingPluginException {
      return const {};
    } on PlatformException {
      return const {};
    }
  }

  static Future<Map<String, dynamic>> voiceAvailability() async {
    try {
      return await _channel.invokeMapMethod<String, dynamic>('voiceAvailability') ?? const {};
    } on PlatformException {
      return const {};
    } on MissingPluginException {
      return const {};
    }
  }

  static Future<String> startSpeechRecognition() async {
    try {
      return await _channel.invokeMethod<String>('startSpeechRecognition') ?? 'unavailable';
    } on PlatformException {
      return 'error';
    } on MissingPluginException {
      return 'unavailable';
    }
  }

  static Future<void> stopSpeechRecognition() async {
    try { await _channel.invokeMethod<void>('stopSpeechRecognition'); }
    on PlatformException { }
    on MissingPluginException { }
  }

  static Future<String> speakText(String text) async {
    try {
      return await _channel.invokeMethod<String>('speakText', {'text': text}) ?? 'unavailable';
    } on PlatformException {
      return 'error';
    } on MissingPluginException {
      return 'unavailable';
    }
  }

  static Future<void> stopSpeaking() async {
    try { await _channel.invokeMethod<void>('stopSpeaking'); }
    on PlatformException { }
    on MissingPluginException { }
  }

  static Future<String> requestMicrophone() async {
    try {
      return await _channel.invokeMethod<String>('requestMicrophone') ?? 'unavailable';
    } on PlatformException {
      return 'error';
    } on MissingPluginException {
      return 'unavailable';
    }
  }

  static Future<String> startLiveIsland() async {
    try {
      return await _channel.invokeMethod<String>('startLiveIsland') ?? 'unavailable';
    } on PlatformException {
      return 'error';
    } on MissingPluginException {
      return 'unavailable';
    }
  }

  static Future<void> stopLiveIsland() async {
    try { await _channel.invokeMethod<void>('stopLiveIsland'); }
    on PlatformException { }
    on MissingPluginException { }
  }

  static Future<void> refreshLiveIsland() async {
    try { await _channel.invokeMethod<void>('refreshLiveIsland'); }
    on PlatformException { }
    on MissingPluginException { }
  }

  static Future<void> updateLiveIslandStatus(String status) async {
    try {
      await _channel.invokeMethod<void>('updateLiveIslandStatus', {'status': status});
    } on PlatformException {
      // Live Island is optional; app functions remain available without it.
    } on MissingPluginException {
      // Native bridge is unavailable on non-Android targets.
    }
  }

  static Future<String> requestNotifications() async {
    try {
      return await _channel.invokeMethod<String>('requestNotifications') ?? 'unavailable';
    } on PlatformException {
      return 'error';
    } on MissingPluginException {
      return 'unavailable';
    }
  }

  static Future<void> openOverlaySettings() async {
    try { await _channel.invokeMethod<void>('openOverlaySettings'); }
    on PlatformException { }
    on MissingPluginException { }
  }

  static Future<void> openAppSettings() async {
    try { await _channel.invokeMethod<void>('openAppSettings'); }
    on PlatformException { }
    on MissingPluginException { }
  }
}
