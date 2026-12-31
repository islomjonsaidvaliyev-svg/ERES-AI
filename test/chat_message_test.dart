import 'package:flutter_test/flutter_test.dart';
import 'package:eres_ai/features/chat/models/chat_message.dart';

void main() {
  test('ChatMessage round-trips through JSON', () {
    final original = ChatMessage(
      text: 'Salom, ERES',
      isUser: true,
      createdAt: DateTime.utc(2026, 12, 31),
    );

    final restored = ChatMessage.fromJson(original.toJson());

    expect(restored.text, original.text);
    expect(restored.isUser, isTrue);
    expect(restored.createdAt, original.createdAt);
  });
}
