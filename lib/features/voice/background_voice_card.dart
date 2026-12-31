import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/services/background_voice_service.dart';
import '../../core/motion/eres_core_visual.dart';
import '../../core/theme/eres_colors.dart';

class BackgroundVoiceCard extends StatefulWidget {
  const BackgroundVoiceCard({super.key, this.onCoreStateChanged});

  final ValueChanged<EresCoreState>? onCoreStateChanged;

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
      if (!mounted) return;
      setState(() => _status = 'Voice event xatosi: $error');
      widget.onCoreStateChanged?.call(EresCoreState.error);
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
    widget.onCoreStateChanged?.call(running ? EresCoreState.listening : EresCoreState.idle);
  }

  void _onEvent(Map<String, dynamic> event) {
    if (!mounted) return;
    final type = event['type']?.toString();
    setState(() {
      if (type == 'status') {
        _status = event['message']?.toString() ?? _status;
      } else if (type == 'wake') {
        _status = event['message']?.toString() ?? 'ERES uyg‘ondi. Buyruqni ayting.';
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
    if (type == 'error') {
      widget.onCoreStateChanged?.call(EresCoreState.error);
    } else if (type == 'stopped') {
      widget.onCoreStateChanged?.call(EresCoreState.paused);
    } else if (type == 'wake' || type == 'status') {
      widget.onCoreStateChanged?.call(
        _running ? EresCoreState.listening : EresCoreState.idle,
      );
    }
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
        widget.onCoreStateChanged?.call(EresCoreState.listening);
      } else {
        await _service.stop();
        if (!mounted) return;
        setState(() {
          _running = false;
          _status = 'Fon tinglashi to‘xtatildi.';
        });
        widget.onCoreStateChanged?.call(EresCoreState.paused);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _running = false;
        _status = error.toString().replaceFirst('Exception: ', '');
      });
      widget.onCoreStateChanged?.call(EresCoreState.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: EresColors.charcoalSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: EresColors.slateBorder),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 16, offset: Offset(0, 6))],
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
                        ? const [Color(0xFF19372D), EresColors.charcoalSurface]
                        : const [EresColors.subtleViolet, EresColors.charcoalSurface],
                  ),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: _running
                      ? const [BoxShadow(color: Color(0x3365C99A), blurRadius: 15, spreadRadius: 1)]
                      : const [],
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Icon(
                    _running ? Icons.graphic_eq_rounded : Icons.mic_none_rounded,
                    key: ValueKey(_running),
                    color: _running ? EresColors.success : EresColors.electricViolet,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hey ERES — fon ovozli boshqaruv', style: TextStyle(fontWeight: FontWeight.w800, color: EresColors.pureWhite)),
                    SizedBox(height: 3),
                    Text('“Hey ERES” — offline wake-word', style: TextStyle(fontSize: 11, color: EresColors.mutedGray)),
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
                  color: _running ? EresColors.success : EresColors.mutedGray,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Text(
                    _status,
                    key: ValueKey(_status),
                    style: const TextStyle(fontSize: 12, color: EresColors.neutralStone, height: 1.45),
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
              decoration: BoxDecoration(color: EresColors.elevatedSurface, borderRadius: BorderRadius.circular(12)),
              child: Text('Oxirgi buyruq: $_lastCommand', style: const TextStyle(fontSize: 12, color: EresColors.pureWhite)),
            ),
          ],
          const SizedBox(height: 12),
          const Text(
            'Yoqilganda Android doimiy bildirishnoma ko‘rsatadi. Bildirishnomadagi Stop tugmasi mikrofon xizmatini to‘xtatadi. Audio bulutga yuborilmaydi. Android Force Stop xizmatni to‘xtatadi.',
            style: TextStyle(fontSize: 11, color: EresColors.mutedGray, height: 1.5),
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
