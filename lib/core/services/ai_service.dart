import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class AiService {
  AiService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _apiKeyName = 'gemini_api_key';
  static const modelName = 'gemini-2.5-flash';
  final FlutterSecureStorage _storage;

  Future<bool> hasApiKey() async {
    final key = await _storage.read(key: _apiKeyName);
    return key != null && key.trim().isNotEmpty;
  }

  Future<void> saveApiKey(String value) async {
    final key = value.trim();
    if (key.isEmpty) throw ArgumentError('API key cannot be empty.');
    await _storage.write(key: _apiKeyName, value: key);
  }

  Future<void> deleteApiKey() => _storage.delete(key: _apiKeyName);

  Future<String> generateReply(String prompt) async {
    final apiKey = await _storage.read(key: _apiKeyName);
    if (apiKey == null || apiKey.trim().isEmpty) {
      throw StateError('Gemini API kaliti sozlamalarda kiritilmagan.');
    }

    final model = GenerativeModel(
      model: modelName,
      apiKey: apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.7,
        maxOutputTokens: 1200,
      ),
    );

    final response = await model.generateContent([Content.text(prompt)]);
    final text = response.text?.trim();
    if (text == null || text.isEmpty) {
      throw StateError('AI javob qaytarmadi. Qayta urinib ko‘ring.');
    }
    return text;
  }
}
