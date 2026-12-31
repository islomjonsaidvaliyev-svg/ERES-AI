import 'package:flutter/services.dart';

class EresNativeBridge {
  static const MethodChannel _channel = MethodChannel('ai.eres/native');

  static Future<Map<String, dynamic>> permissionSnapshot() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>('permissionSnapshot');
      return result ?? const {};
    } on MissingPluginException {
      return const {};
    } on PlatformException {
      return const {};
    }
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
    try { await _channel.invokeMethod<void>('stopLiveIsland'); } on PlatformException { } on MissingPluginException { }
  }

  static Future<void> refreshLiveIsland() async {
    try { await _channel.invokeMethod<void>('refreshLiveIsland'); } on PlatformException { } on MissingPluginException { }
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
    try { await _channel.invokeMethod<void>('openOverlaySettings'); } on PlatformException { }
  }

  static Future<void> openAppSettings() async {
    try { await _channel.invokeMethod<void>('openAppSettings'); } on PlatformException { }
  }
}
