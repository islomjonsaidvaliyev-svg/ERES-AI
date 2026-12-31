import 'package:flutter/material.dart';

import '../../core/services/ai_service.dart';
import '../voice/background_voice_card.dart';

class ProviderSettingsPage extends StatefulWidget {
  const ProviderSettingsPage({super.key});

  @override
  State<ProviderSettingsPage> createState() => _ProviderSettingsPageState();
}

class _ProviderSettingsPageState extends State<ProviderSettingsPage> {
  final _ai = AiService();
  final _keyController = TextEditingController();
  final _endpointController = TextEditingController();
  final _modelController = TextEditingController();

  bool _configured = false;
  bool _loading = true;
  bool _saving = false;
  bool _showKey = false;
  String _provider = 'local';
  String? _status;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    try {
      final values = await Future.wait<Object>([
        _ai.hasApiKey(),
        _ai.selectedProvider(),
        _ai.localEndpoint(),
        _ai.localModel(),
      ]);
      if (!mounted) return;
      setState(() {
        _configured = values[0] as bool;
        _provider = values[1] as String;
        _endpointController.text = values[2] as String;
        _modelController.text = values[3] as String;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _status = 'Sozlamalarni yuklab bo‘lmadi: $error';
      });
    }
  }

  @override
  void dispose() {
    _keyController.dispose();
    _endpointController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  Future<void> _saveLocal() async {
    setState(() {
      _saving = true;
      _status = null;
    });
    try {
      await _ai.saveLocalConfig(
        endpoint: _endpointController.text,
        model: _modelController.text,
      );
      if (!mounted) return;
      setState(() {
        _status = 'Local AI sozlamalari saqlandi. Server holati birinchi '
            'xabar yuborilganda tekshiriladi.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _status = 'Saqlab bo‘lmadi: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveProvider() async {
    setState(() {
      _saving = true;
      _status = null;
    });
    try {
      await _ai.saveProvider(_provider);
      if (!mounted) return;
      setState(() {
        _status = _provider == 'local'
            ? 'Local AI tanlandi. Chat so‘rovlari sozlangan endpointga yuboriladi.'
            : 'Gemini tanlandi. Chat matnlari Google serverlariga yuboriladi.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _status = 'Provider tanlanmadi: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveKey() async {
    setState(() {
      _saving = true;
      _status = null;
    });
    try {
      await _ai.saveApiKey(_keyController.text);
      _keyController.clear();
      if (!mounted) return;
      setState(() {
        _configured = true;
        _status = 'Gemini API kaliti Android Secure Storage’da saqlandi.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _status = 'Kalitni saqlab bo‘lmadi: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _removeKey() async {
    await _ai.deleteApiKey();
    if (!mounted) return;
    setState(() {
      _configured = false;
      _status = 'Gemini API kaliti qurilmadan o‘chirildi.';
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    final colors = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 30),
      children: [
        Text(
          'AI Brain',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 5),
        Text(
          'Local + Cloud provider boshqaruvi',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 22),
        _Panel(
          title: 'Faol AI provider',
          subtitle: 'Chat javoblari qaysi serverda yaratilishini tanlang.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                value: _provider,
                decoration: const InputDecoration(
                  labelText: 'Provider',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'local',
                    child: Text('Local AI — qurilmadagi server'),
                  ),
                  DropdownMenuItem(
                    value: 'gemini',
                    child: Text('Google Gemini — Cloud AI'),
                  ),
                ],
                onChanged: _saving
                    ? null
                    : (value) {
                        if (value != null) setState(() => _provider = value);
                      },
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _saving ? null : _saveProvider,
                child: const Text('Provider tanlovini saqlash'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _Panel(
          title: 'Local AI server',
          subtitle: 'Ollama yoki OpenAI-compatible API endpoint.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _endpointController,
                autocorrect: false,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Chat completions endpoint',
                  hintText: 'http://127.0.0.1:11434/v1/chat/completions',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _modelController,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'Model nomi',
                  hintText: 'qwen2.5:1.5b',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _saving ? null : _saveLocal,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Local sozlamalarni saqlash'),
              ),
              const SizedBox(height: 7),
              Text(
                'Bu sozlama modelni o‘rnatmaydi. Ollama yoki boshqa mos server '
                'alohida ishga tushirilgan bo‘lishi kerak. Endpointga ulanish '
                'hali tekshirilmagan.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.4,
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _Panel(
          title: 'Google Gemini',
          subtitle: 'Cloud provider — model: ${AiService.modelName}',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    _configured
                        ? Icons.check_circle_rounded
                        : Icons.info_outline_rounded,
                    size: 18,
                    color: _configured ? Colors.green : colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _configured
                        ? 'API kaliti saqlangan'
                        : 'API kaliti ulanmagan',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _keyController,
                obscureText: !_showKey,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(
                  labelText: 'Gemini API key',
                  hintText: 'Kalitni kiriting',
                  suffixIcon: IconButton(
                    tooltip: _showKey ? 'Kalitni yashirish' : 'Kalitni ko‘rsatish',
                    onPressed: () => setState(() => _showKey = !_showKey),
                    icon: Icon(
                      _showKey ? Icons.visibility_off : Icons.visibility,
                    ),
                  ),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: _saving || _keyController.text.trim().isEmpty
                    ? null
                    : _saveKey,
                child: const Text('Kalitni xavfsiz saqlash'),
              ),
              if (_configured)
                TextButton(
                  onPressed: _saving ? null : _removeKey,
                  child: const Text('Saqlangan kalitni o‘chirish'),
                ),
            ],
          ),
        ),
        if (_status != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(_status!, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
        const SizedBox(height: 18),
        const BackgroundVoiceCard(),
        const SizedBox(height: 14),
        Text(
          'Maxfiylik: Local tanlanganda chat matni ko‘rsatilgan endpointga '
          'yuboriladi. Gemini tanlanganda chat Google Gemini xizmatiga '
          'yuboriladi. Providerlar orasida yashirin avtomatik almashish yo‘q. '
          'API kaliti Android Secure Storage’da saqlanadi.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.5,
              ),
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 15),
            child,
          ],
        ),
      ),
    );
  }
}
