import 'package:flutter_test/flutter_test.dart';
import 'package:eres_ai/core/services/ai_service.dart';

void main() {
  group('AiService.isValidLocalEndpoint', () {
    test('accepts localhost and loopback HTTP endpoints', () {
      expect(
        AiService.isValidLocalEndpoint(
          'http://127.0.0.1:11434/v1/chat/completions',
        ),
        isTrue,
      );
      expect(
        AiService.isValidLocalEndpoint(
          'http://localhost:11434/v1/chat/completions',
        ),
        isTrue,
      );
    });

    test('accepts private LAN HTTP endpoints', () {
      expect(
        AiService.isValidLocalEndpoint(
          'http://192.168.1.25:11434/v1/chat/completions',
        ),
        isTrue,
      );
      expect(
        AiService.isValidLocalEndpoint(
          'http://10.0.0.8:8000/v1/chat/completions',
        ),
        isTrue,
      );
    });

    test('rejects plaintext public hosts', () {
      expect(
        AiService.isValidLocalEndpoint(
          'http://example.com/v1/chat/completions',
        ),
        isFalse,
      );
    });

    test('allows HTTPS hosts and rejects embedded credentials', () {
      expect(
        AiService.isValidLocalEndpoint(
          'https://ai.example.com/v1/chat/completions',
        ),
        isTrue,
      );
      expect(
        AiService.isValidLocalEndpoint(
          'http://user:password@127.0.0.1:11434/v1/chat/completions',
        ),
        isFalse,
      );
    });

    test('rejects incomplete or unsupported URLs', () {
      expect(AiService.isValidLocalEndpoint(''), isFalse);
      expect(AiService.isValidLocalEndpoint('localhost:11434'), isFalse);
      expect(
        AiService.isValidLocalEndpoint(
          'ftp://127.0.0.1:11434/model',
        ),
        isFalse,
      );
    });
  });
}
