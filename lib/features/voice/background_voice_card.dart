import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/services/background_voice_service.dart';

class BackgroundVoiceCard extends StatefulWidget {
  const BackgroundVoiceCard({super.key});

  @override
  State<BackgroundVoiceCard> createState() => _BackgroundVoiceCardState();
}

class _BackgroundVoiceCardState extends State<BackgroundVoiceCard> {
  final _service = BackgroundVoiceService();
  StreamSubscription<Map<String, dynamic>>? _subscription;
  bool _running = false;
  bool _busy = true;
  String _status = 'Holat tekshirilmoqda…';
  String? _lastCommand;

  @override
  void initState() {
    super.initState();
    _refresh();
    _subscription = _service.events.listen(_onEvent, onError: (Object error) {
      if (mounted) setState(() => _status = 'Voice event xatosi: $error');
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    final running = await _service.isRunning();
    final pendingCommand = await _service.takePendingCommand();
    if (!mounted) return;
    setState(() {
      _running = running;
      _busy = false;
      if (pendingCommand != null && pendingCommand.isNotEmpty) {
        _lastCommand = pendingCommand;
      }
      _status = running ? 'Fon xizmati ishlayapti.' : 'Hozir o‘chiq.';
    });
  }

  void _onEvent(Map<String, dynamic> event) {
    if (!mounted) return;
    final type = event['type']?.toString();
    setState(() {
      if (type == 'status') {
        _status = event['message']?.toString() ?? _status;
      } else if (type == 'command') {
        _lastCommand = event['text']?.toString();
        _status = 'Buyruq qurilmada tanildi.';
      } else if (type == 'error') {
        _status = event['message']?.toString() ?? 'Ovoz xizmatida xatolik.';
        _running = false;
      } else if (type == 'stopped') {
        _running = false;
        _status = 'Fon tinglashi to‘xtatildi.';
      }
    });
  }

  Future<void> _toggle(bool value) async {
    setState(() {
      _busy = true;
      _status = value ? 'Ruxsatlar tekshirilmoqda…' : 'To‘xtatilmoqda…';
    });
    try {
      if (value) {
        await _service.start();
        if (!mounted) return;
        setState(() {
          _running = true;
          _status = 'Model yuklanadi, so‘ng “Hey ERES” kutish boshlanadi.';
        });
      } else {
        await _service.stop();
        if (!mounted) return;
        setState(() {
          _running = false;
          _status = 'Fon tinglashi to‘xtatildi.';
        });
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _running = false;
        _status = error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD7EAF4)),
        boxShadow: const [BoxShadow(color: Color(0x0A31536A), blurRadius: 16, offset: Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _running
                        ? const [Color(0xFFDDF8EE), Color(0xFFE5F1FF)]
                        : const [Color(0xFFE8F4FA), Color(0xFFF1F0FF)],
                  ),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: _running
                      ? const [BoxShadow(color: Color(0x3354B88A), blurRadius: 15, spreadRadius: 1)]
                      : const [],
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Icon(
                    _running ? Icons.graphic_eq_rounded : Icons.mic_none_rounded,
                    key: ValueKey(_running),
                    color: _running ? const Color(0xFF238765) : const Color(0xFF4E82B8),
                  ),
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hey ERES — fon ovozli boshqaruv', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF172B3A))),
                    SizedBox(height: 3),
                    Text('“Hey ERES” — offline wake-word', style: TextStyle(fontSize: 11, color: Color(0xFF718797))),
                  ],
                ),
              ),
              Switch.adaptive(value: _running, onChanged: _busy ? null : _toggle),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Icon(
                  _running ? Icons.radio_button_checked : Icons.info_outline,
                  key: ValueKey(_running),
                  size: 16,
                  color: _running ? const Color(0xFF3D9B79) : const Color(0xFF7B91A0),
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Text(
                    _status,
                    key: ValueKey(_status),
                    style: const TextStyle(fontSize: 12, color: Color(0xFF526B7A), height: 1.45),
                  ),
                ),
              ),
            ],
          ),
          if (_lastCommand != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(color: const Color(0xFFF2F8FC), borderRadius: BorderRadius.circular(12)),
              child: Text('Oxirgi buyruq: $_lastCommand', style: const TextStyle(fontSize: 12, color: Color(0xFF172B3A))),
            ),
          ],
          const SizedBox(height: 12),
          const Text(
            'Yoqilganda Android doimiy bildirishnoma ko‘rsatadi. Bildirishnomadagi Stop tugmasi mikrofon xizmatini to‘xtatadi. Audio bulutga yuborilmaydi. Android Force Stop xizmatni to‘xtatadi.',
            style: TextStyle(fontSize: 11, color: Color(0xFF718797), height: 1.5),
          ),
          if (_busy) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(minHeight: 2),
          ],
        ],
      ),
    );
  }
}
