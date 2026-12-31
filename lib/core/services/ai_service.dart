import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../features/chat/models/chat_message.dart';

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


  Future<String> analyzeImage(List<int> bytes, {String mimeType = 'image/jpeg'}) async {
    final apiKey = await _storage.read(key: _apiKeyName);
    if (apiKey == null || apiKey.trim().isEmpty) {
      throw StateError('Gemini API kaliti sozlamalarda kiritilmagan.');
    }
    final model = GenerativeModel(
      model: modelName,
      apiKey: apiKey,
      systemInstruction: Content.system(
        'Siz ERES Vision yordamchisisiz. Rasmni diqqat bilan tahlil qiling. Ko‘rinmaydigan narsalarni taxmin qilib fakt sifatida aytmang. O‘zbek tilida qisqa, aniq va foydali javob bering.',
      ),
    );
    final response = await model.generateContent([
      Content.multi([
        TextPart('Ushbu rasmni tahlil qiling. Nimalar ko‘rinmoqda? Muhim detallarni tushuntiring.'),
        DataPart(mimeType, bytes),
      ]),
    ]);
    final result = response.text?.trim();
    if (result == null || result.isEmpty) {
      throw StateError('Vision tahlili javob qaytarmadi.');
    }
    return result;
  }

  Future<String> generateReply(List<ChatMessage> conversation) async {
    final apiKey = await _storage.read(key: _apiKeyName);
    if (apiKey == null || apiKey.trim().isEmpty) {
      throw StateError('Gemini API kaliti sozlamalarda kiritilmagan.');
    }
    if (conversation.isEmpty) {
      throw ArgumentError('Conversation cannot be empty.');
    }

    final model = GenerativeModel(
      model: modelName,
      apiKey: apiKey,
      systemInstruction: Content.system(
        'Siz ERES nomli foydali Android AI yordamchisiz. Foydalanuvchi bilan o‘zbek tilida, lotin yozuvida gaplashing; foydalanuvchi boshqa tilni tanlasa, o‘sha tilda javob bering. Javoblar aniq, tabiiy va amaliy bo‘lsin. Telefon amallarini bajarganingizni faqat ilova tasdiqlaganida ayting. Sizda hozir mahalliy buyruqlar: budilnik sozlash oynasini ochish, Calendar tadbirini tayyorlash, ruxsat bilan kontakt qidirish, qo‘llab-quvvatlanadigan ilovalarni ochish, web qidiruvni ochish, telefon raqamini Dialer’da ko‘rsatish va SMS matnini xabar ilovasiga tayyorlash. Qo‘ng‘iroqni yoki SMSni o‘zingiz yubormaysiz; foydalanuvchi Android ilovasida tasdiqlaydi. Boshqa qurilma funksiyalari mavjud deb da’vo qilmang. API kaliti bo‘lmasa, oddiy mahalliy buyruqlar ishlashini, AI suhbat uchun provider API kaliti kerakligini tushuntiring.',
      ),
      generationConfig: GenerationConfig(
        temperature: 0.7,
        maxOutputTokens: 1200,
      ),
    );

    // Send recent turns so ERES can respond with conversational context.
    final recentTurns = conversation.length > 20
        ? conversation.sublist(conversation.length - 20)
        : conversation;
    final contents = recentTurns.map((message) {
      return Content(
        message.isUser ? 'user' : 'model',
        [TextPart(message.text)],
      );
    }).toList();

    final response = await model.generateContent(contents);
    final text = response.text?.trim();
    if (text == null || text.isEmpty) {
      throw StateError('AI javob qaytarmadi. Qayta urinib ko‘ring.');
    }
    return text;
  }
}
