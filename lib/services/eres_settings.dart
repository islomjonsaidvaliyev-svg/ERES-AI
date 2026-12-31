import 'package:shared_preferences/shared_preferences.dart';

class EresSettings {
  EresSettings(this._prefs);
  final SharedPreferences _prefs;

  bool get darkMode => _prefs.getBool('eres.dark_mode') ?? true;
  bool get liveIslandEnabled => _prefs.getBool('eres.live_island_enabled') ?? false;
  bool get showResponsePreview => _prefs.getBool('eres.show_response_preview') ?? false;
  bool get voiceAnimation => _prefs.getBool('eres.voice_animation') ?? true;
  String get preferredBrain => _prefs.getString('eres.preferred_brain') ?? 'local';

  Future<void> setDarkMode(bool value) async => _prefs.setBool('eres.dark_mode', value);
  Future<void> setLiveIslandEnabled(bool value) async => _prefs.setBool('eres.live_island_enabled', value);
  Future<void> setShowResponsePreview(bool value) async => _prefs.setBool('eres.show_response_preview', value);
  Future<void> setVoiceAnimation(bool value) async => _prefs.setBool('eres.voice_animation', value);
  Future<void> setPreferredBrain(String value) async => _prefs.setString('eres.preferred_brain', value);
}
