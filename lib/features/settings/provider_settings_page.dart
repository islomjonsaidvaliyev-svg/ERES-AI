import 'package:flutter/material.dart';
import '../../core/services/ai_service.dart';
import '../../core/theme/eres_colors.dart';
import '../voice/background_voice_card.dart';

class ProviderSettingsPage extends StatefulWidget {
  const ProviderSettingsPage({super.key});

  @override
  State<ProviderSettingsPage> createState() => _ProviderSettingsPageState();
}

class _ProviderSettingsPageState extends State<ProviderSettingsPage> {
  final _ai = AiService();
  final _keyController = TextEditingController();
  bool _configured = false;
  bool _loading = true;
  bool _saving = false;
  bool _showKey = false;
  String? _status;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final configured = await _ai.hasApiKey();
    if (!mounted) return;
    setState(() {
      _configured = configured;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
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
        _status = 'API kaliti qurilmada xavfsiz saqlandi.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _status = 'Saqlab bo‘lmadi: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _remove() async {
    await _ai.deleteApiKey();
    if (!mounted) return;
    setState(() {
      _configured = false;
      _status = 'API kaliti qurilmadan o‘chirildi.';
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 30),
      children: [
        const Text('Settings', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: EresColors.pureWhite)),
        const SizedBox(height: 5),
        const Text('AI provider va xavfsizlik sozlamalari', style: TextStyle(color: EresColors.mutedGray, fontSize: 13)),
        const SizedBox(height: 25),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: EresColors.charcoalSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: EresColors.slateBorder),
            boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 20, offset: Offset(0, 8))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, color: EresColors.electricViolet),
                  SizedBox(width: 10),
                  Text('Google Gemini', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 8),
              const Text('Model: gemini-2.5-flash', style: TextStyle(color: EresColors.mutedGray, fontSize: 12)),
              const SizedBox(height: 13),
              Row(
                children: [
                  Icon(_configured ? Icons.check_circle : Icons.warning_amber_rounded, size: 17, color: _configured ? EresColors.success : EresColors.coralRed),
                  const SizedBox(width: 7),
                  Text(_configured ? 'API kaliti sozlangan' : 'API kaliti ulanmagan', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _keyController,
                obscureText: !_showKey,
                autocorrect: false,
                enableSuggestions: false,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Gemini API key',
                  hintText: 'API kalitni kiriting',
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _showKey = !_showKey),
                    icon: Icon(_showKey ? Icons.visibility_off : Icons.visibility),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving || _keyController.text.trim().isEmpty ? null : _save,
                  style: FilledButton.styleFrom(backgroundColor: EresColors.electricViolet, minimumSize: const Size.fromHeight(48)),
                  child: _saving ? const CircularProgressIndicator(color: Colors.white) : const Text('Kalitni xavfsiz saqlash'),
                ),
              ),
              if (_configured) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: _remove,
                    child: const Text('Saqlangan kalitni o‘chirish'),
                  ),
                ),
              ],
              if (_status != null) ...[
                const SizedBox(height: 8),
                Text(_status!, style: const TextStyle(fontSize: 12, color: EresColors.neutralStone)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        const BackgroundVoiceCard(),
        const SizedBox(height: 14),
        const Text('API kaliti ERES ichida kodga yozilmaydi; Android secure storage orqali qurilmada saqlanadi. API foydalanish limitlari va to‘lov shartlari provider hisobiga bog‘liq.', style: TextStyle(color: EresColors.mutedGray, fontSize: 12, height: 1.5)),
      ],
    );
  }
}
