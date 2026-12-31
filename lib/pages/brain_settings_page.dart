import 'package:flutter/material.dart';

import '../services/eres_ai_service.dart';

class BrainSettingsPage extends StatefulWidget {
  const BrainSettingsPage({super.key, required this.service});
  final EresAiService service;

  @override
  State<BrainSettingsPage> createState() => _BrainSettingsPageState();
}

class _BrainSettingsPageState extends State<BrainSettingsPage> {
  final localUrl = TextEditingController();
  final localModel = TextEditingController();
  final cloudUrl = TextEditingController();
  final cloudModel = TextEditingController();
  final cloudKey = TextEditingController();
  bool loading = true;
  bool saving = false;
  bool obscureKey = true;
  bool testingLocal = false;
  bool testingCloud = false;
  String cloudTestStatus = 'Hali tekshirilmagan';
  String localTestStatus = 'Hali tekshirilmagan';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final config = await widget.service.loadConfig();
    if (!mounted) return;
    localUrl.text = config.localUrl;
    localModel.text = config.localModel;
    cloudUrl.text = config.cloudUrl;
    cloudModel.text = config.cloudModel;
    cloudKey.text = config.cloudApiKey;
    setState(() => loading = false);
  }

  Future<void> _testLocal() async {
    setState(() { testingLocal = true; localTestStatus = 'Ulanish tekshirilmoqda…'; });
    try {
      await widget.service.saveConfig(EresBrainConfig(
        localUrl: localUrl.text,
        localModel: localModel.text,
        cloudUrl: cloudUrl.text,
        cloudModel: cloudModel.text,
        cloudApiKey: cloudKey.text.trim(),
      ));
      final models = await widget.service.getLocalModels();
      if (!mounted) return;
      final selectedAvailable = models.any((model) =>
          model == localModel.text.trim() ||
          model.startsWith('${localModel.text.trim()}:'));
      setState(() {
        localTestStatus = models.isEmpty
            ? 'Ollama ishlayapti, lekin model o‘rnatilmagan.'
            : selectedAvailable
                ? 'Ulandi. ${models.length} ta model topildi; tanlangan model mavjud.'
                : 'Ulandi. Modellar: ${models.join(', ')}. Tanlangan model ro‘yxatda yo‘q.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => localTestStatus = 'Ulanmadi: $error');
    } finally {
      if (mounted) setState(() => testingLocal = false);
    }
  }

  Future<void> _testCloud() async {
    setState(() { testingCloud = true; cloudTestStatus = 'Cloud providerga test so‘rovi yuborilmoqda…'; });
    try {
      await widget.service.saveConfig(EresBrainConfig(
        localUrl: localUrl.text,
        localModel: localModel.text,
        cloudUrl: cloudUrl.text,
        cloudModel: cloudModel.text,
        cloudApiKey: cloudKey.text.trim(),
      ));
      final reply = await widget.service.send(
        brain: 'cloud',
        prompt: 'ERES ulanish testi. Faqat “Ulanish muvaffaqiyatli” deb javob bering.',
        history: const [
          {'role': 'user', 'text': 'ERES ulanish testi. Faqat “Ulanish muvaffaqiyatli” deb javob bering.'},
        ],
      );
      if (!mounted) return;
      setState(() => cloudTestStatus = reply.isNotEmpty
          ? 'Ulandi. Provider javob qaytardi.'
          : 'Provider bo‘sh javob qaytardi.');
    } catch (error) {
      if (!mounted) return;
      setState(() => cloudTestStatus = 'Ulanmadi: $error');
    } finally {
      if (mounted) setState(() => testingCloud = false);
    }
  }

  Future<void> _save() async {
    setState(() => saving = true);
    try {
      await widget.service.saveConfig(EresBrainConfig(
        localUrl: localUrl.text,
        localModel: localModel.text,
        cloudUrl: cloudUrl.text,
        cloudModel: cloudModel.text,
        cloudApiKey: cloudKey.text.trim(),
      ));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('AI ulanish sozlamalari xavfsiz saqlandi.')),
      );
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Saqlash xatosi: $error')));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  void dispose() {
    localUrl.dispose();
    localModel.dispose();
    cloudUrl.dispose();
    cloudModel.dispose();
    cloudKey.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('AI miyalarini sozlash')),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('Local AI · Ollama', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 6),
                  const Text('Telefoningizdagi Termux/Ollama serveri bilan ishlaydi. Server ishlayotgan bo‘lishi kerak.'),
                  const SizedBox(height: 12),
                  TextField(controller: localUrl, decoration: const InputDecoration(labelText: 'Local server URL', hintText: 'http://127.0.0.1:11434')),
                  const SizedBox(height: 10),
                  TextField(controller: localModel, decoration: const InputDecoration(labelText: 'Local model', hintText: 'qwen2.5:1.5b')),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: testingLocal ? null : _testLocal,
                    icon: testingLocal
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.wifi_tethering),
                    label: const Text('Local serverni tekshirish'),
                  ),
                  Text(localTestStatus, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 24),
                  Text('Cloud AI · OpenAI-compatible', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 6),
                  const Text('HTTPS endpoint va provider bergan API key kerak. API key telefonning secure storage qismida saqlanadi.'),
                  const SizedBox(height: 12),
                  TextField(controller: cloudUrl, decoration: const InputDecoration(labelText: 'Cloud API base URL', hintText: 'https://api.openai.com/v1')),
                  const SizedBox(height: 10),
                  TextField(controller: cloudModel, decoration: const InputDecoration(labelText: 'Cloud model', hintText: 'gpt-4o-mini')),
                  const SizedBox(height: 10),
                  TextField(
                    controller: cloudKey,
                    obscureText: obscureKey,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(
                      labelText: 'Cloud API key',
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => obscureKey = !obscureKey),
                        icon: Icon(obscureKey ? Icons.visibility : Icons.visibility_off),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: testingCloud ? null : _testCloud,
                    icon: testingCloud
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.cloud_done_outlined),
                    label: const Text('Cloud ulanishini sinash'),
                  ),
                  Text(
                    cloudTestStatus,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  const Text('Sinov providerga haqiqiy test so‘rovini yuboradi va oz miqdorda API foydalanishini keltirib chiqarishi mumkin.'),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: saving ? null : _save,
                    icon: saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save),
                    label: const Text('Sozlamalarni saqlash'),
                  ),
                  const SizedBox(height: 10),
                  const Text('Xavfsizlik: Local HTTP faqat shu qurilmadagi loopback manziliga ruxsat etiladi. Cloud ulanishi HTTPS bilan ishlaydi. API keyni hech kimga yubormang.'),
                ],
              ),
      );
}
