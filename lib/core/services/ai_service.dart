import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/chat/models/chat_message.dart';

/// Provider boundary for ERES chat and vision requests.
///
/// Gemini credentials are stored in Android-backed secure storage. Local
/// OpenAI-compatible endpoints are configurable and never receive a cloud key.
class AiService {
  AiService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _apiKeyName = 'gemini_api_key';
  static const _providerKey = 'eres_ai_provider';
  static const _localEndpointKey = 'eres_local_ai_endpoint';
  static const _localModelKey = 'eres_local_ai_model';

  static const modelName = 'gemini-2.5-flash';
  static const defaultLocalEndpoint =
      'http://127.0.0.1:11434/v1/chat/completions';
  static const defaultLocalModel = 'qwen2.5:1.5b';

  final FlutterSecureStorage _storage;

  Future<SharedPreferences> get _preferences =>
      SharedPreferences.getInstance();

  Future<String> selectedProvider() async {
    final prefs = await _preferences;
    return prefs.getString(_providerKey) ?? 'local';
  }

  Future<void> saveProvider(String provider) async {
    if (!const {'local', 'gemini'}.contains(provider)) {
      throw ArgumentError.value(provider, 'provider', 'Unsupported provider');
    }
    final prefs = await _preferences;
    await prefs.setString(_providerKey, provider);
  }

  Future<String> localEndpoint() async {
    final prefs = await _preferences;
    return prefs.getString(_localEndpointKey) ?? defaultLocalEndpoint;
  }

  Future<String> localModel() async {
    final prefs = await _preferences;
    return prefs.getString(_localModelKey) ?? defaultLocalModel;
  }

  Future<void> saveLocalConfig({
    required String endpoint,
    required String model,
  }) async {
    if (!isValidLocalEndpoint(endpoint)) {
      throw ArgumentError(
        'Endpoint to‘liq URL bo‘lishi kerak. Oddiy HTTP faqat localhost yoki '
        'private tarmoq manzillariga ruxsat etiladi; login/parolni URL ichiga yozmang.',
      );
    }
    if (model.trim().isEmpty) {
      throw ArgumentError('Local model nomini kiriting.');
    }
    final prefs = await _preferences;
    await prefs.setString(_localEndpointKey, uri.toString());
    await prefs.setString(_localModelKey, model.trim());
  }

  static bool isValidLocalEndpoint(String endpoint) {
    final uri = Uri.tryParse(endpoint.trim());
    return uri != null &&
        uri.hasScheme &&
        const {'http', 'https'}.contains(uri.scheme) &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty &&
        (uri.scheme == 'https' || _isPrivateNetworkHost(uri.host));
  }

  static bool _isPrivateNetworkHost(String host) {
    final normalized = host.toLowerCase();
    if (normalized == 'localhost' ||
        normalized.endsWith('.localhost') ||
        normalized.endsWith('.local')) {
      return true;
    }
    final address = InternetAddress.tryParse(normalized);
    if (address == null) return false;
    if (address.type == InternetAddressType.IPv4) {
      final bytes = address.rawAddress;
      return bytes[0] == 10 ||
          bytes[0] == 127 ||
          (bytes[0] == 169 && bytes[1] == 254) ||
          (bytes[0] == 172 && bytes[1] >= 16 && bytes[1] <= 31) ||
          (bytes[0] == 192 && bytes[1] == 168);
    }
    final bytes = address.rawAddress;
    return address.isLoopback || (bytes[0] & 0xfe) == 0xfc;
  }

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

  Future<String> analyzeImage(
    List<int> bytes, {
    String mimeType = 'image/jpeg',
  }) async {
    final apiKey = await _storage.read(key: _apiKeyName);
    if (apiKey == null || apiKey.trim().isEmpty) {
      throw StateError('Gemini API kaliti sozlamalarda kiritilmagan.');
    }
    final model = GenerativeModel(
      model: modelName,
      apiKey: apiKey,
      systemInstruction: Content.system(
        'Siz ERES Vision yordamchisisiz. Rasmni diqqat bilan tahlil qiling. '
        'Ko‘rinmaydigan narsalarni taxmin qilib fakt sifatida aytmang. '
        'O‘zbek tilida qisqa, aniq va foydali javob bering.',
      ),
    );
    final response = await model.generateContent([
      Content.multi([
        TextPart(
          'Ushbu rasmni tahlil qiling. Nimalar ko‘rinmoqda? '
          'Muhim detallarni tushuntiring.',
        ),
        DataPart(mimeType, Uint8List.fromList(bytes)),
      ]),
    ]);
    final result = response.text?.trim();
    if (result == null || result.isEmpty) {
      throw StateError('Vision tahlili javob qaytarmadi.');
    }
    return result;
  }

  Future<String> generateReply(List<ChatMessage> conversation) async {
    if (conversation.isEmpty) {
      throw ArgumentError('Conversation cannot be empty.');
    }
    final recentTurns = conversation.length > 20
        ? conversation.sublist(conversation.length - 20)
        : conversation;

    switch (await selectedProvider()) {
      case 'local':
        return _generateLocalReply(recentTurns);
      case 'gemini':
        return _generateGeminiReply(recentTurns);
      default:
        throw StateError('Noma’lum AI provider tanlangan.');
    }
  }

  Future<String> _generateLocalReply(List<ChatMessage> conversation) async {
    final endpoint = await localEndpoint();
    final model = await localModel();
    final uri = Uri.parse(endpoint);
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);

    try {
      final request = await client.postUrl(uri).timeout(
            const Duration(seconds: 15),
          );
      request.headers.contentType = ContentType.json;
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.add(utf8.encode(jsonEncode({
        'model': model,
        'stream': false,
        'messages': [
          {
            'role': 'system',
            'content':
                'Siz ERES nomli Android AI yordamchisiz. O‘zbek tilida, '
                    'lotin yozuvida, qisqa va amaliy javob bering. '
                    'Qurilma amallarini bajarganingizni faqat ilova '
                    'tasdiqlaganida ayting.',
          },
          ...conversation.map((message) => {
                'role': message.isUser ? 'user' : 'assistant',
                'content': message.text,
              }),
        ],
      })));

      final response = await request.close().timeout(
            const Duration(seconds: 60),
          );
      final body = await utf8.decoder.bind(response).join().timeout(
            const Duration(seconds: 15),
          );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final detail = body.length > 240 ? body.substring(0, 240) : body;
        throw HttpException(
          'Local AI HTTP ${response.statusCode}: $detail',
          uri: uri,
        );
      }

      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Local AI noto‘g‘ri JSON qaytardi.');
      }
      final choices = decoded['choices'];
      final first = choices is List && choices.isNotEmpty ? choices.first : null;
      final message = first is Map ? first['message'] : null;
      final text = message is Map ? message['content']?.toString().trim() : null;
      if (text == null || text.isEmpty) {
        throw StateError(
          'Local AI javob qaytarmadi. Model va endpointni tekshiring.',
        );
      }
      return text;
    } on SocketException catch (error) {
      throw StateError(
        'Local AI serveriga ulanib bo‘lmadi. Server ishlayotganini va '
        'endpointni tekshiring. (${error.message})',
      );
    } on HandshakeException {
      throw StateError('Local AI HTTPS ulanishi xavfsiz o‘rnatilmadi.');
    } on FormatException {
      throw StateError('Local AI serveri OpenAI-compatible JSON qaytarmadi.');
    } finally {
      client.close(force: true);
    }
  }

  Future<String> _generateGeminiReply(List<ChatMessage> conversation) async {
    final apiKey = await _storage.read(key: _apiKeyName);
    if (apiKey == null || apiKey.trim().isEmpty) {
      throw StateError('Gemini API kaliti sozlamalarda kiritilmagan.');
    }

    final model = GenerativeModel(
      model: modelName,
      apiKey: apiKey,
      systemInstruction: Content.system(
        'Siz ERES nomli foydali Android AI yordamchisiz. '
        'Foydalanuvchi bilan o‘zbek tilida, lotin yozuvida gaplashing; '
        'foydalanuvchi boshqa tilni tanlasa, o‘sha tilda javob bering. '
        'Javoblar aniq, tabiiy va amaliy bo‘lsin. Telefon amallarini '
        'bajarganingizni faqat ilova tasdiqlaganida ayting. '
        'Qo‘ng‘iroqni yoki SMSni o‘zingiz yubormaysiz; foydalanuvchi '
        'Android ilovasida tasdiqlaydi. Boshqa qurilma funksiyalari '
        'mavjud deb da’vo qilmang.',
      ),
      generationConfig: GenerationConfig(
        temperature: 0.7,
        maxOutputTokens: 1200,
      ),
    );

    final contents = conversation.map((message) {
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
