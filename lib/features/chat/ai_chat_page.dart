import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/services/ai_service.dart';
import '../../core/services/voice_service.dart';
import '../../core/services/background_voice_service.dart';
import '../../core/services/device_command_service.dart';
import '../../core/services/eres_command_service.dart';
import '../../core/motion/eres_core_visual.dart';
import '../../core/theme/eres_colors.dart';
import 'data/chat_history_store.dart';
import 'models/chat_message.dart';

const _ink = EresColors.pureWhite;
const _muted = EresColors.mutedGray;
const _blue = EresColors.electricViolet;

class AiChatPage extends StatefulWidget {
  const AiChatPage({super.key, this.onCoreStateChanged});

  final ValueChanged<EresCoreState>? onCoreStateChanged;

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _ai = AiService();
  final _history = ChatHistoryStore();
  final _voice = VoiceService();
  final _backgroundVoice = BackgroundVoiceService();
  final _eresCommands = EresCommandService();
  StreamSubscription<Map<String, dynamic>>? _backgroundSubscription;
  final List<ChatMessage> _messages = [];
  bool _loading = true;
  bool _sending = false;
  bool _listening = false;
  String? _error;
  String? _queuedVoiceCommand;

  @override
  void initState() {
    super.initState();
    _loadHistory();
    _backgroundSubscription = _backgroundVoice.events.listen((event) {
      if (event['type'] == 'command') {
        final command = event['text']?.toString().trim() ?? '';
        if (command.isNotEmpty && mounted) {
          if (_sending) {
            _queuedVoiceCommand = command;
          } else {
            _input.text = command;
            _send();
          }
        }
      }
    });
  }

  Future<void> _loadHistory() async {
    try {
      final saved = await _history.load();
      if (!mounted) return;
      setState(() {
        _messages.addAll(saved);
        _loading = false;
      });
      final pendingCommand = await _backgroundVoice.takePendingCommand();
      if (pendingCommand != null && pendingCommand.trim().isNotEmpty && mounted) {
        _input.text = pendingCommand.trim();
        await _send();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Suhbat tarixini yuklab bo‘lmadi: $error';
      });
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    _backgroundSubscription?.cancel();
    _voice.dispose();
    super.dispose();
  }

  Future<void> _toggleListening() async {
    if (_listening) {
      await _voice.stopListening();
      if (mounted) setState(() => _listening = false);
      widget.onCoreStateChanged?.call(EresCoreState.paused);
      return;
    }

    setState(() => _error = null);
    try {
      final available = await _voice.initialize(
        onStatus: (status) {
          if (!mounted) return;
          setState(() => _listening = status == 'listening');
          widget.onCoreStateChanged?.call(status == 'listening' ? EresCoreState.listening : EresCoreState.idle);
        },
        onError: (message) {
          if (!mounted) return;
          setState(() {
            _listening = false;
            _error = 'Ovoz tanishda xatolik: $message';
          });
          widget.onCoreStateChanged?.call(EresCoreState.error);
        },
      );
      if (!mounted) return;
      if (!available) {
        setState(() => _error = 'Bu qurilmada nutqni tanish xizmati topilmadi.');
        return;
      }
      await _voice.startListening(
        onResult: (words, isFinal) {
          if (!mounted) return;
          setState(() {
            _input.text = words;
            _input.selection = TextSelection.collapsed(offset: words.length);
            if (isFinal) _listening = false;
          });
        },
      );
      if (mounted) setState(() => _listening = true);
      widget.onCoreStateChanged?.call(EresCoreState.listening);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _listening = false;
        _error = 'Mikrofonni ishga tushirib bo‘lmadi: $error';
      });
      widget.onCoreStateChanged?.call(EresCoreState.error);
    }
  }

  Future<void> _send() async {
    final prompt = _input.text.trim();
    if (prompt.isEmpty || _sending) return;

    if (_listening) {
      await _voice.stopListening();
      if (!mounted) return;
    }
    _input.clear();
    widget.onCoreStateChanged?.call(EresCoreState.thinking);
    setState(() {
      _error = null;
      _listening = false;
      _sending = true;
      _messages.add(ChatMessage(text: prompt, isUser: true, createdAt: DateTime.now()));
    });
    _jumpToBottom();

    try {
      await _history.save(_messages);
      if (!mounted) return;
      final commandReply = await _eresCommands.handle(prompt);
      final localReply = commandReply ?? await DeviceCommandService().handle(context, prompt);
      final reply = localReply ?? await _ai.generateReply(_messages);
      if (!mounted) return;
      setState(() {
        _messages.add(ChatMessage(text: reply, isUser: false, createdAt: DateTime.now()));
      });
      widget.onCoreStateChanged?.call(EresCoreState.success);
      await _history.save(_messages);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = _friendlyError(error));
      widget.onCoreStateChanged?.call(EresCoreState.error);
    } finally {
      if (mounted) {
        setState(() => _sending = false);
        final queuedCommand = _queuedVoiceCommand;
        _queuedVoiceCommand = null;
        if (queuedCommand != null && queuedCommand.trim().isNotEmpty) {
          _input.text = queuedCommand.trim();
          Future<void>.microtask(_send);
        }
        Future<void>.delayed(const Duration(milliseconds: 850), () {
          if (mounted) widget.onCoreStateChanged?.call(EresCoreState.idle);
        });
        _jumpToBottom();
      }
    }
  }

  String _friendlyError(Object error) {
    final message = error.toString().replaceFirst('Exception: ', '');
    if (message.contains('API key') || message.contains('kaliti')) {
      return 'Avval Settings bo‘limida Gemini API kalitini saqlang.';
    }
    return 'Ulanishda muammo yuz berdi. Internet va API sozlamalarini tekshiring. ($message)';
  }

  void _jumpToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _speakMessage(String text) async {
    try {
      await _voice.stopSpeaking();
      await _voice.speak(text);
    } catch (error) {
      if (mounted) setState(() => _error = 'Ovoz chiqarib bo‘lmadi: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 14),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Chat', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: _ink)),
                    SizedBox(height: 5),
                    Text('ERES intelligence', style: TextStyle(color: _muted, fontSize: 13)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Ovozli javobni to‘xtatish',
                onPressed: _voice.stopSpeaking,
                icon: const Icon(Icons.volume_off_rounded, color: _muted),
              ),
              const Icon(Icons.auto_awesome_rounded, color: _blue, size: 25),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _messages.isEmpty
                  ? const _EmptyChat()
                  : ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
                      itemCount: _messages.length + (_sending ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _messages.length) return const _TypingBubble();
                        final message = _messages[index];
                        return _MessageBubble(
                          message: message,
                          onSpeak: message.isUser ? null : () => _speakMessage(message.text),
                        );
                      },
                    ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: EresColors.elevatedSurface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(_error!, style: const TextStyle(color: EresColors.coralRed, fontSize: 12)),
            ),
          ),
        if (_listening)
          const Padding(
            padding: EdgeInsets.only(bottom: 5),
            child: Text('Tinglayapman… gapiring, so‘ng mikrofonni bosing', style: TextStyle(color: _blue, fontSize: 11, fontWeight: FontWeight.w600)),
          ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    minLines: 1,
                    maxLines: 5,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: 'ERES’dan so‘rang...',
                      filled: true,
                      fillColor: EresColors.charcoalSurface,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: const BorderSide(color: EresColors.slateBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: const BorderSide(color: EresColors.slateBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: const BorderSide(color: EresColors.electricViolet, width: 1.5),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                SizedBox(
                  height: 50,
                  width: 48,
                  child: IconButton.filledTonal(
                    tooltip: _listening ? 'Tinglashni to‘xtatish' : 'Ovoz orqali yozish',
                    onPressed: _sending ? null : _toggleListening,
                    style: IconButton.styleFrom(
                      backgroundColor: _listening ? EresColors.subtleViolet : EresColors.charcoalSurface,
                      foregroundColor: _listening ? EresColors.electricViolet : _blue,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    icon: Icon(_listening ? Icons.mic_rounded : Icons.mic_none_rounded),
                  ),
                ),
                const SizedBox(width: 7),
                SizedBox(
                  height: 50,
                  width: 50,
                  child: FilledButton(
                    onPressed: _sending ? null : _send,
                    style: FilledButton.styleFrom(
                      backgroundColor: _blue,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
                      padding: EdgeInsets.zero,
                    ),
                    child: _sending
                        ? const SizedBox(width: 19, height: 19, child: CircularProgressIndicator(strokeWidth: 2, color: EresColors.pureWhite))
                        : const Icon(Icons.arrow_upward_rounded),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyChat extends StatelessWidget {
  const _EmptyChat();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(34),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.forum_outlined, size: 42, color: _blue),
            const SizedBox(height: 15),
            const Text('Suhbatni boshlang', style: TextStyle(color: _ink, fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 7),
            Text('Savolingizni yozing yoki mikrofon orqali gapiring. Gemini ulangan bo‘lsa, ERES javob beradi.', textAlign: TextAlign.center, style: TextStyle(color: _muted, height: 1.4)),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, this.onSpeak});
  final ChatMessage message;
  final VoidCallback? onSpeak;

  @override
  Widget build(BuildContext context) {
    final user = message.isUser;
    return Align(
      alignment: user ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .84),
        margin: const EdgeInsets.only(bottom: 11),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: user ? EresColors.subtleViolet : EresColors.charcoalSurface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(user ? 18 : 5),
            bottomRight: Radius.circular(user ? 5 : 18),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SelectableText(message.text, style: const TextStyle(color: _ink, height: 1.45, fontSize: 14)),
            if (onSpeak != null)
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(minWidth: 34, minHeight: 30),
                  padding: EdgeInsets.zero,
                  tooltip: 'Javobni ovoz chiqarib o‘qish',
                  onPressed: onSpeak,
                  icon: const Icon(Icons.volume_up_rounded, size: 18, color: _blue),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(bottom: 12),
        child: Text('ERES javob tayyorlamoqda…', style: TextStyle(color: _muted, fontSize: 12, fontStyle: FontStyle.italic)),
      ),
    );
  }
}
