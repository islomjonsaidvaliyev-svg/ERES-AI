import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/eres_colors.dart';

class EresFunToolsPage extends StatefulWidget {
  const EresFunToolsPage({super.key});

  @override
  State<EresFunToolsPage> createState() => _EresFunToolsPageState();
}

class _EresFunToolsPageState extends State<EresFunToolsPage> {
  static const _memoryKey = 'eres_where_memory_v1';
  final List<Map<String, String>> _memories = [];
  bool _loading = true;
  String? _mood;
  String? _musicIdea;
  String? _coinResult;
  Timer? _focusTimer;
  int _focusSeconds = 25 * 60;
  bool _focusRunning = false;
  int _questionIndex = 0;
  int _score = 0;
  int? _selectedAnswer;
  bool _answered = false;

  static const _questions = <Map<String, Object>>[
    {
      'q': 'Ingliz tilida “kitob” qanday aytiladi?',
      'a': ['Book', 'Pen', 'School', 'Window'],
      'correct': 0,
      'why': 'Book — kitob degani.',
    },
    {
      'q': 'Quyosh qaysi tomondan chiqadi?',
      'a': ['G‘arb', 'Shimol', 'Sharq', 'Janub'],
      'correct': 2,
      'why': 'Quyosh sharqdan chiqadi.',
    },
    {
      'q': '12 × 8 nechaga teng?',
      'a': ['86', '96', '108', '106'],
      'correct': 1,
      'why': '12 × 8 = 96.',
    },
    {
      'q': 'Suvning kimyoviy formulasi qaysi?',
      'a': ['CO₂', 'O₂', 'NaCl', 'H₂O'],
      'correct': 3,
      'why': 'Suv molekulasi H₂O formulasi bilan ifodalanadi.',
    },
    {
      'q': '“Спасибо” so‘zining o‘zbekcha ma’nosi nima?',
      'a': ['Iltimos', 'Rahmat', 'Salom', 'Xayr'],
      'correct': 1,
      'why': '“Спасибо” — rahmat.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadMemories();
  }

  Future<void> _loadMemories() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final decoded = jsonDecode(prefs.getString(_memoryKey) ?? '[]');
      if (decoded is List) {
        for (final item in decoded) {
          if (item is Map && item['note'] is String && item['createdAt'] is String) {
            _memories.add({
              'note': item['note'] as String,
              'createdAt': item['createdAt'] as String,
            });
          }
        }
      }
    } catch (_) {
      // Ignore malformed local notes and keep the page usable.
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _saveMemories() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_memoryKey, jsonEncode(_memories));
  }

  Future<void> _addMemory() async {
    final controller = TextEditingController();
    final note = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Nimani eslab qolay?'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 180,
          minLines: 1,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Masalan: Kalitni kirish eshigi yonidagi javonga qo‘ydim.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Bekor qilish'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Eslab qol'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (note == null || note.isEmpty) return;
    setState(() {
      _memories.insert(0, {
        'note': note,
        'createdAt': DateTime.now().toIso8601String(),
      });
      if (_memories.length > 100) _memories.removeLast();
    });
    await _saveMemories();
  }

  Future<void> _findMemory() async {
    final controller = TextEditingController();
    final query = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Nimani qidiryapsiz?'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Masalan: kalit'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Bekor qilish'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Qidirish'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (query == null || query.isEmpty) return;
    final matches = _memories.where((item) =>
        item['note']!.toLowerCase().contains(query.toLowerCase())).toList();
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eslab qolingan ma’lumotlar'),
        content: Text(matches.isEmpty
            ? '“$query” bo‘yicha saqlangan eslatma topilmadi.'
            : matches.take(5).map((item) => '• ${item['note']}').join('\n\n')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Yopish'),
          ),
        ],
      ),
    );
  }

  void _startFocus() {
    if (_focusRunning) return;
    setState(() => _focusRunning = true);
    _focusTimer?.cancel();
    _focusTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_focusSeconds <= 1) {
        timer.cancel();
        setState(() {
          _focusSeconds = 0;
          _focusRunning = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fokus vaqti tugadi. Tanaffus qilishni unutmang!')),
        );
      } else {
        setState(() => _focusSeconds--);
      }
    });
  }

  void _pauseFocus() {
    _focusTimer?.cancel();
    setState(() => _focusRunning = false);
  }

  void _resetFocus() {
    _focusTimer?.cancel();
    setState(() {
      _focusRunning = false;
      _focusSeconds = 25 * 60;
    });
  }

  void _tossCoin() {
    final result = Random().nextBool() ? 'Gerb' : 'Raqam';
    setState(() => _coinResult = result);
  }

  void _chooseMood(String mood, String idea) {
    setState(() {
      _mood = mood;
      _musicIdea = idea;
    });
  }

  void _answer(int index) {
    if (_answered) return;
    final correct = _questions[_questionIndex]['correct'] as int;
    setState(() {
      _selectedAnswer = index;
      _answered = true;
      if (index == correct) _score++;
    });
  }

  void _nextQuestion() {
    setState(() {
      _questionIndex = (_questionIndex + 1) % _questions.length;
      if (_questionIndex == 0) _score = 0;
      _selectedAnswer = null;
      _answered = false;
    });
  }

  @override
  void dispose() {
    _focusTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      backgroundColor: EresColors.obsidianBlack,
      appBar: AppBar(
        title: const Text('ERES Fun & Focus'),
        backgroundColor: EresColors.obsidianBlack,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          _section('KAYFIYAT DJ', 'Kayfiyatingizga mos musiqa kayfiyatini tanlang'),
          _moodCard(),
          const SizedBox(height: 20),
          _section('VAQT DETEKTIVI', 'O‘zingiz aytgan joylashuv eslatmalarini saqlang'),
          _memoryCard(),
          const SizedBox(height: 20),
          _section('QAT’IY USTOZ', 'Dars paytida muloyim fokus taymeri'),
          _focusCard(),
          const SizedBox(height: 20),
          _section('TANGA VA ZAR', 'Ikkilanganingizda tasodifiy qur’a'),
          _coinCard(),
          const SizedBox(height: 20),
          _section('ZAKOVAT', 'Savollarga javob bering va ball to‘plang'),
          _quizCard(),
          const SizedBox(height: 12),
          const Text(
            'Eslatma: Vaqt detektivi faqat o‘zingiz saqlagan yozuvlarni qidiradi. Musiqa hozircha tavsiya qilinadi; avtomatik ijro xizmati keyingi integratsiyada ulanadi.',
            style: TextStyle(color: EresColors.mutedGray, fontSize: 11, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _section(String title, String subtitle) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1)),
      const SizedBox(height: 4),
      Text(subtitle, style: const TextStyle(color: EresColors.mutedGray, fontSize: 11)),
    ],
  );

  BoxDecoration _decoration() => BoxDecoration(
    color: EresColors.charcoalSurface,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(color: EresColors.slateBorder),
  );

  Widget _moodCard() => Container(
    margin: const EdgeInsets.only(top: 10),
    padding: const EdgeInsets.all(14),
    decoration: _decoration(),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: 8, runSpacing: 8, children: [
        _moodButton('Quvnoq', 'Yengil pop yoki upbeat instrumental'),
        _moodButton('Tinch', 'Ambient yoki sokin pianino'),
        _moodButton('Diqqat', 'Lyricsiz lo-fi yoki instrumental'),
        _moodButton('Ruhlantiruvchi', 'Energetik instrumental'),
        _moodButton('Charchagan', 'Sokin akustik yoki tabiat tovushlari'),
      ]),
      if (_musicIdea != null) ...[
        const SizedBox(height: 12),
        Text('$_mood kayfiyati uchun:', style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(_musicIdea!, style: const TextStyle(color: EresColors.mutedGray)),
      ],
    ]),
  );

  Widget _moodButton(String mood, String idea) => ChoiceChip(
    label: Text(mood),
    selected: _mood == mood,
    onSelected: (_) => _chooseMood(mood, idea),
  );

  Widget _memoryCard() => Container(
    margin: const EdgeInsets.only(top: 10),
    padding: const EdgeInsets.all(14),
    decoration: _decoration(),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('${_memories.length} ta eslatma saqlangan',
          style: const TextStyle(color: EresColors.mutedGray, fontSize: 12)),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: OutlinedButton.icon(
          onPressed: _addMemory,
          icon: const Icon(Icons.add),
          label: const Text('Eslab qol'),
        )),
        const SizedBox(width: 8),
        Expanded(child: FilledButton.icon(
          onPressed: _findMemory,
          icon: const Icon(Icons.search),
          label: const Text('Qidirish'),
        )),
      ]),
      if (_memories.isNotEmpty)
        ..._memories.take(3).map((item) => ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.push_pin_outlined, color: EresColors.electricViolet),
          title: Text(item['note']!, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12)),
        )),
    ]),
  );

  Widget _focusCard() {
    final minutes = (_focusSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_focusSeconds % 60).toString().padLeft(2, '0');
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(16),
      decoration: _decoration(),
      child: Column(children: [
        Text('$minutes:$seconds',
            style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w800, fontFeatures: [])),
        const Text('25 daqiqalik fokus sessiyasi',
            style: TextStyle(color: EresColors.mutedGray, fontSize: 11)),
        const SizedBox(height: 12),
        Wrap(spacing: 8, children: [
          FilledButton.icon(
            onPressed: _focusRunning ? null : _startFocus,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Boshlash'),
          ),
          OutlinedButton.icon(
            onPressed: _focusRunning ? _pauseFocus : _resetFocus,
            icon: Icon(_focusRunning ? Icons.pause : Icons.restart_alt),
            label: Text(_focusRunning ? 'Pauza' : 'Qayta boshlash'),
          ),
        ]),
        const SizedBox(height: 8),
        const Text('ERES sizni koyimaydi — faqat diqqatni jamlashga yordam beradi.',
            textAlign: TextAlign.center,
            style: TextStyle(color: EresColors.mutedGray, fontSize: 11)),
      ]),
    );
  }

  Widget _coinCard() => Container(
    margin: const EdgeInsets.only(top: 10),
    padding: const EdgeInsets.all(16),
    decoration: _decoration(),
    child: Column(children: [
      Icon(Icons.toll_rounded, size: 42, color: EresColors.electricViolet),
      const SizedBox(height: 8),
      Text(_coinResult ?? 'Qur’a hali tashlanmadi',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      FilledButton.icon(
        onPressed: _tossCoin,
        icon: const Icon(Icons.casino_outlined),
        label: const Text('Tangani tashla'),
      ),
      const SizedBox(height: 4),
      const Text('Natija tasodifiy; muhim qarorlarni faqat qur’aga topshirmang.',
          style: TextStyle(color: EresColors.mutedGray, fontSize: 10)),
    ]),
  );

  Widget _quizCard() {
    final question = _questions[_questionIndex];
    final answers = question['a'] as List<String>;
    final correct = question['correct'] as int;
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(14),
      decoration: _decoration(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Expanded(child: Text('Mini viktorina', style: TextStyle(fontWeight: FontWeight.w800))),
          Text('Ball: $_score', style: const TextStyle(color: EresColors.electricViolet, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 12),
        Text(question['q'] as String, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        ...List.generate(answers.length, (index) {
          final isCorrect = index == correct;
          final selected = index == _selectedAnswer;
          return Container(
            margin: const EdgeInsets.only(bottom: 7),
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _answered ? null : () => _answer(index),
              style: OutlinedButton.styleFrom(
                alignment: Alignment.centerLeft,
                side: BorderSide(
                  color: _answered && (isCorrect || selected)
                      ? EresColors.electricViolet
                      : EresColors.slateBorder,
                ),
              ),
              child: Text(answers[index]),
            ),
          );
        }),
        if (_answered) ...[
          Text(
            question['why'] as String,
            style: const TextStyle(color: EresColors.mutedGray, fontSize: 12),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _nextQuestion,
              child: const Text('Keyingi savol'),
            ),
          ),
        ],
      ]),
    );
  }
}
