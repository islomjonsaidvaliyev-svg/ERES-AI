import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/theme/eres_colors.dart';

class FocusTimerPage extends StatefulWidget {
  const FocusTimerPage({super.key});
  @override
  State<FocusTimerPage> createState() => _FocusTimerPageState();
}

class _FocusTimerPageState extends State<FocusTimerPage> {
  Timer? _ticker;
  int _focusMinutes = 25;
  int _remainingSeconds = 25 * 60;
  bool _isBreak = false;
  bool _running = false;
  DateTime? _finishAt;

  int get _totalSeconds => (_isBreak ? 5 : _focusMinutes) * 60;
  String get _timeLabel {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return minutes + ':' + seconds;
  }

  void _start() {
    if (_running || _remainingSeconds <= 0) return;
    _ticker?.cancel();
    setState(() {
      _running = true;
      _finishAt = DateTime.now().add(Duration(seconds: _remainingSeconds));
    });
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final finishAt = _finishAt;
    if (finishAt == null) return;
    final left = finishAt.difference(DateTime.now()).inSeconds;
    if (left <= 0) {
      _ticker?.cancel();
      _ticker = null;
      setState(() {
        _remainingSeconds = 0;
        _running = false;
        _finishAt = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_isBreak ? 'Tanaffus tugadi. Davom etishga tayyorsiz!' : 'Fokus vaqti tugadi. Qisqa tanaffus qiling.')));
      return;
    }
    if (mounted) setState(() => _remainingSeconds = left);
  }

  void _pause() {
    if (!_running) return;
    final left = _finishAt?.difference(DateTime.now()).inSeconds ?? 0;
    _ticker?.cancel();
    _ticker = null;
    setState(() {
      _remainingSeconds = left.clamp(0, _totalSeconds).toInt();
      _running = false;
      _finishAt = null;
    });
  }

  void _reset() {
    _ticker?.cancel();
    setState(() {
      _running = false;
      _finishAt = null;
      _remainingSeconds = _totalSeconds;
    });
  }

  void _selectMode(bool isBreak) {
    if (_isBreak == isBreak) return;
    _ticker?.cancel();
    setState(() {
      _running = false;
      _finishAt = null;
      _isBreak = isBreak;
      _remainingSeconds = _totalSeconds;
    });
  }

  void _selectDuration(int minutes) {
    if (_isBreak) return;
    _ticker?.cancel();
    setState(() {
      _focusMinutes = minutes;
      _running = false;
      _finishAt = null;
      _remainingSeconds = minutes * 60;
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _totalSeconds == 0 ? 0.0 : _remainingSeconds / _totalSeconds;
    return Scaffold(
      backgroundColor: const EresColors.obsidianBlack,
      appBar: AppBar(backgroundColor: const EresColors.obsidianBlack, title: const Text('Focus Timer', style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: _isBreak ? const [EresColors.charcoalSurface, EresColors.elevatedSurface] : const [EresColors.charcoalSurface, EresColors.subtleViolet], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(children: [
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Fokus'), icon: Icon(Icons.bolt_rounded)),
                  ButtonSegment(value: true, label: Text('Tanaffus'), icon: Icon(Icons.spa_rounded)),
                ],
                selected: {_isBreak},
                onSelectionChanged: (selection) => _selectMode(selection.first),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: 238,
                height: 238,
                child: Stack(alignment: Alignment.center, children: [
                  SizedBox.expand(child: CircularProgressIndicator(value: progress, strokeWidth: 11, strokeCap: StrokeCap.round, backgroundColor: EresColors.slateBorder, color: _isBreak ? const EresColors.success : const EresColors.electricViolet)),
                  Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(_isBreak ? Icons.spa_rounded : Icons.center_focus_strong_rounded, color: const EresColors.electricViolet, size: 27),
                    const SizedBox(height: 9),
                    AnimatedSwitcher(duration: const Duration(milliseconds: 180), child: Text(_timeLabel, key: ValueKey(_timeLabel), style: const TextStyle(fontSize: 43, fontWeight: FontWeight.w900, letterSpacing: -1.8, color: EresColors.pureWhite)),
                    ),
                    Text(_running ? 'VAQT HISOBLANMOQDA' : _remainingSeconds == 0 ? 'YAKUNLANDI' : 'TAYYOR', style: const TextStyle(fontSize: 9, letterSpacing: 1.4, fontWeight: FontWeight.w800, color: EresColors.mutedGray)),
                  ]),
                ]),
              ),
              const SizedBox(height: 26),
              Row(children: [
                Expanded(child: OutlinedButton.icon(onPressed: _reset, icon: const Icon(Icons.refresh_rounded), label: const Text('Qayta'))),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: FilledButton.icon(
                  onPressed: _running ? _pause : _start,
                  icon: Icon(_running ? Icons.pause_rounded : Icons.play_arrow_rounded),
                  label: Text(_running ? 'Pauza' : 'Boshlash'),
                  style: FilledButton.styleFrom(backgroundColor: const EresColors.electricViolet, foregroundColor: EresColors.pureWhite, padding: const EdgeInsets.symmetric(vertical: 14)),
                )),
              ]),
            ]),
          ),
          if (!_isBreak) ...[
            const SizedBox(height: 22),
            const Text('FOKUS DAVOMIYLIGI', style: TextStyle(color: EresColors.mutedGray, fontSize: 12, letterSpacing: 1.3, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Wrap(spacing: 9, children: [15, 25, 45].map((minutes) => ChoiceChip(
              label: Text(minutes.toString() + ' daqiqa'),
              selected: _focusMinutes == minutes,
              onSelected: _running ? null : (_) => _selectDuration(minutes),
            )).toList()),
          ],
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(color: EresColors.charcoalSurface, borderRadius: BorderRadius.circular(18), border: Border.all(color: const EresColors.slateBorder)),
            child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.info_outline_rounded, color: EresColors.electricViolet),
              SizedBox(width: 11),
              Expanded(child: Text('Taymer ilova ochiq turganda ishlaydi. Telefon fon rejimida yoki o‘chirilganda signal berishi kafolatlanmaydi.', style: TextStyle(color: EresColors.mutedGray, fontSize: 12, height: 1.45))),
            ]),
          ),
        ],
      ),
    );
  }
}
