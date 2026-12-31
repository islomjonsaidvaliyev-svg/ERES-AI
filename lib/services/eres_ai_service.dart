import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class EresBrainConfig {
  const EresBrainConfig({
    required this.localUrl,
    required this.localModel,
    required this.cloudUrl,
    required this.cloudModel,
    required this.cloudApiKey,
  });

  final String localUrl;
  final String localModel;
  final String cloudUrl;
  final String cloudModel;
  final String cloudApiKey;
}

class EresAiService {
  EresAiService({FlutterSecureStorage? storage, http.Client? client})
      : _storage = storage ?? const FlutterSecureStorage(),
        _client = client ?? http.Client();

  final FlutterSecureStorage _storage;
  final http.Client _client;

  Future<EresBrainConfig> loadConfig() async => EresBrainConfig(
        localUrl: await _storage.read(key: 'eres.local_url') ?? 'http://127.0.0.1:11434',
        localModel: await _storage.read(key: 'eres.local_model') ?? 'qwen2.5:1.5b',
        cloudUrl: await _storage.read(key: 'eres.cloud_url') ?? 'https://api.openai.com/v1',
        cloudModel: await _storage.read(key: 'eres.cloud_model') ?? 'gpt-4o-mini',
        cloudApiKey: await _storage.read(key: 'eres.cloud_api_key') ?? '',
      );

  Future<void> saveConfig(EresBrainConfig config) async {
    await _storage.write(key: 'eres.local_url', value: config.localUrl.trim());
    await _storage.write(key: 'eres.local_model', value: config.localModel.trim());
    await _storage.write(key: 'eres.cloud_url', value: config.cloudUrl.trim());
    await _storage.write(key: 'eres.cloud_model', value: config.cloudModel.trim());
    if (config.cloudApiKey.isEmpty) {
      await _storage.delete(key: 'eres.cloud_api_key');
    } else {
      await _storage.write(key: 'eres.cloud_api_key', value: config.cloudApiKey);
    }
  }

  Future<List<String>> getLocalModels() async {
    final config = await loadConfig();
    final response = await _client
        .get(_endpoint(config.localUrl, '/api/tags', allowHttp: true))
        .timeout(const Duration(seconds: 8));
    final data = _decode(response);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw EresAiException(_errorMessage(data, response.statusCode));
    }
    final models = data['models'];
    if (models is! List) {
      throw const EresAiException('Ollama modeli ro‘yxati noto‘g‘ri formatda.');
    }
    return models
        .whereType<Map>()
        .map((item) => item['name']?.toString() ?? '')
        .where((name) => name.isNotEmpty)
        .toList(growable: false);
  }

  Future<String> send({
    required String brain,
    required String prompt,
    List<Map<String, String>> history = const [],
  }) async {
    if (prompt.trim().isEmpty) throw const EresAiException('Xabar bo‘sh.');
    final config = await loadConfig();
    if (brain == 'local') {
      final uri = _endpoint(config.localUrl, '/api/chat', allowHttp: true);
      final response = await _client
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'model': config.localModel,
              'stream': false,
              'messages': [
                {
                  'role': 'system',
                  'content': 'Siz ERES yordamchisisiz. Har doim o‘zbek tilida, lotin yozuvida, aniq va foydali javob bering. Texnik nomlar, API, Flutter, Android, Termux kabi atamalarni asl shaklida qoldiring. Bilmagan narsangizni to‘qimang.'
                },
                ...history.where((item) => item['role'] == 'user' || item['role'] == 'assistant').toList().take(20).map((item) => {'role': item['role']!, 'content': item['text'] ?? ''}),
              ],
            }),
          )
          .timeout(const Duration(seconds: 120));
      final data = _decode(response);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw EresAiException(_errorMessage(data, response.statusCode));
      }
      final message = data['message'];
      final text = message is Map ? message['content']?.toString() : null;
      if (text == null || text.trim().isEmpty) {
        throw const EresAiException('Local model bo‘sh javob qaytardi.');
      }
      return text.trim();
    }

    if (config.cloudApiKey.isEmpty) {
      throw const EresAiException('Cloud API key kiritilmagan. Sozlamalardan provider ma’lumotlarini kiriting.');
    }
    final uri = _endpoint(config.cloudUrl, '/chat/completions', allowHttp: false);
    final response = await _client
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${config.cloudApiKey}',
          },
          body: jsonEncode({
            'model': config.cloudModel,
            'messages': [
              {
                'role': 'system',
                'content': 'You are ERES, an assistant fluent in Uzbek. Always answer in Uzbek Latin script unless the user explicitly requests another language. Keep technical names such as API, Flutter, Android, and Termux unchanged. Never invent facts.'
              },
              ...history
                  .where((item) => item['role'] == 'user' || item['role'] == 'assistant')
                  .toList()
                  .take(20)
                  .map((item) => {
                        'role': item['role']!,
                        'content': item['text'] ?? '',
                      }),
            ],
          }),
        )
        .timeout(const Duration(seconds: 120));
    final data = _decode(response);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw EresAiException(_errorMessage(data, response.statusCode));
    }
    final choices = data['choices'];
    final first = choices is List && choices.isNotEmpty ? choices.first : null;
    final message = first is Map ? first['message'] : null;
    final text = message is Map ? message['content']?.toString() : null;
    if (text == null || text.trim().isEmpty) {
      throw const EresAiException('Cloud model bo‘sh javob qaytardi.');
    }
    return text.trim();
  }

  Uri _endpoint(String base, String suffix, {required bool allowHttp}) {
    final uri = Uri.tryParse(base.trim());
    if (uri == null || !uri.hasAuthority || (uri.scheme != 'https' && !(allowHttp && uri.scheme == 'http'))) {
      throw EresAiException(allowHttp
          ? 'Local URL http:// yoki https:// bilan boshlanishi kerak.'
          : 'Cloud provider xavfsizlik uchun HTTPS ishlatishi kerak.');
    }
    if (allowHttp && uri.scheme == 'http' && !{'127.0.0.1', 'localhost', '[::1]'}.contains(uri.host)) {
      throw const EresAiException('Xavfsizlik uchun Local HTTP faqat shu telefonning localhost manziliga ruxsat etiladi.');
    }
    final cleanPath = uri.path.replaceFirst(RegExp(r'/+$'), '');
    return uri.replace(path: '$cleanPath$suffix', query: null, fragment: null);
  }

  Map<String, dynamic> _decode(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
      throw const EresAiException('Provider noto‘g‘ri JSON qaytardi.');
    } on FormatException {
      throw const EresAiException('Provider javobi JSON formatida emas.');
    }
  }

  String _errorMessage(Map<String, dynamic> data, int status) {
    final error = data['error'];
    if (error is Map && error['message'] != null) return error['message'].toString();
    if (error is String) return error;
    return 'AI server xatosi: HTTP $status';
  }
}

class EresAiException implements Exception {
  const EresAiException(this.message);
  final String message;
  @override
  String toString() => message;
}
