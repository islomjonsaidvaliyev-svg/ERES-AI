import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/services/ai_service.dart';

class VisionPage extends StatefulWidget {
  const VisionPage({super.key});
  @override
  State<VisionPage> createState() => _VisionPageState();
}

class _VisionPageState extends State<VisionPage> {
  final _picker = ImagePicker();
  final _ai = AiService();
  XFile? _image;
  String? _answer;
  String? _error;
  bool _busy = false;

  Future<void> _pick(ImageSource source) async {
    try {
      final file = await _picker.pickImage(source: source, imageQuality: 88, maxWidth: 1800);
      if (file == null || !mounted) return;
      setState(() { _image = file; _answer = null; _error = null; });
    } catch (e) {
      if (mounted) setState(() => _error = 'Rasmni tanlab bo‘lmadi: $e');
    }
  }

  Future<void> _analyze() async {
    final image = _image;
    if (image == null || _busy) return;
    setState(() { _busy = true; _error = null; _answer = null; });
    try {
      final bytes = await image.readAsBytes();
      final mime = image.path.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg';
      final answer = await _ai.analyzeImage(bytes, mimeType: mime);
      if (mounted) setState(() => _answer = answer);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F8FC),
      appBar: AppBar(title: const Text('ERES Vision'), backgroundColor: const Color(0xFFF2F8FC)),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            height: 280,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFFDDECF5))),
            clipBehavior: Clip.antiAlias,
            child: _image == null
                ? const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.image_search_rounded, size: 58, color: Color(0xFF8ABBD8)), SizedBox(height: 12), Text('Rasm tanlang yoki kamera oching', style: TextStyle(color: Color(0xFF718797)))]))
                : Image.file(File(_image!.path), fit: BoxFit.contain),
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: _busy ? null : () => _pick(ImageSource.gallery), icon: const Icon(Icons.photo_library_outlined), label: const Text('Galereya'))),
            const SizedBox(width: 10),
            Expanded(child: OutlinedButton.icon(onPressed: _busy ? null : () => _pick(ImageSource.camera), icon: const Icon(Icons.camera_alt_outlined), label: const Text('Kamera'))),
          ]),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: _image == null || _busy ? null : _analyze,
            icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.auto_awesome_rounded),
            label: Text(_busy ? 'Tahlil qilinmoqda…' : 'ERES bilan tahlil qilish'),
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF4E9BCB), minimumSize: const Size.fromHeight(50)),
          ),
          if (_error != null) ...[const SizedBox(height: 14), Text(_error!, style: const TextStyle(color: Colors.red))],
          if (_answer != null) ...[
            const SizedBox(height: 18),
            Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: SelectableText(_answer!, style: const TextStyle(height: 1.5, color: Color(0xFF172B3A)))),
          ],
          const SizedBox(height: 12),
          const Text('Vision tahlili Gemini API orqali bajariladi. Rasm tahlil uchun providerga yuboriladi.', style: TextStyle(fontSize: 11, color: Color(0xFF718797))),
        ],
      ),
    );
  }
}
