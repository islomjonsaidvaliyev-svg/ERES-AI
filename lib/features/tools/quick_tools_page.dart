import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class QuickToolsPage extends StatefulWidget {
  const QuickToolsPage({super.key});
  @override
  State<QuickToolsPage> createState() => _QuickToolsPageState();
}

class _QuickToolsPageState extends State<QuickToolsPage> {
  String _display = '0';
  double? _storedValue;
  String? _pendingOperator;
  bool _replaceNext = false;
  double get _currentValue => double.tryParse(_display) ?? 0;

  String _format(double value) {
    if (!value.isFinite) return 'Xatolik';
    if (value.abs() < 1e-10) return '0';
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(7).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }

  void _input(String value) {
    setState(() {
      if (_replaceNext || _display == '0' || _display == 'Xatolik') {
        _display = value == '.' ? '0.' : value;
        _replaceNext = false;
      } else if (value != '.' || !_display.contains('.')) {
        _display += value;
      }
    });
  }

  void _chooseOperator(String operator) {
    setState(() {
      if (_storedValue != null && _pendingOperator != null && !_replaceNext) {
        _applyOperation();
      }
      _storedValue = _currentValue;
      _pendingOperator = operator;
      _replaceNext = true;
    });
  }

  void _applyOperation() {
    final left = _storedValue;
    final operator = _pendingOperator;
    if (left == null || operator == null) return;
    final right = _currentValue;
    late final double result;
    switch (operator) {
      case '+': result = left + right; break;
      case '−': result = left - right; break;
      case '×': result = left * right; break;
      case '÷': result = right == 0 ? double.nan : left / right; break;
      default: return;
    }
    _display = _format(result);
    _storedValue = null;
    _pendingOperator = null;
    _replaceNext = true;
  }

  void _equals() {
    if (_pendingOperator == null || _storedValue == null) return;
    setState(_applyOperation);
  }

  void _clear() {
    setState(() {
      _display = '0';
      _storedValue = null;
      _pendingOperator = null;
      _replaceNext = false;
    });
  }

  void _percent() => setState(() {
    _display = _format(_currentValue / 100);
    _replaceNext = true;
  });

  void _toggleSign() => setState(() => _display = _format(-_currentValue));

  Future<void> _copyResult() async {
    await Clipboard.setData(ClipboardData(text: _display));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Natija nusxalandi')));
  }

  Widget _key(String label, {VoidCallback? onTap, bool accent = false, bool operator = false}) {
    return SizedBox(
      height: 64,
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: accent ? const Color(0xFF397FA9) : operator ? const Color(0xFFE2F0FA) : Colors.white,
          foregroundColor: accent ? Colors.white : const Color(0xFF27445A),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: accent ? const Color(0xFF397FA9) : const Color(0xFFE5EEF4))),
        ),
        child: Text(label, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final keys = <Widget>[
      _key('AC', onTap: _clear, operator: true),
      _key('±', onTap: _toggleSign, operator: true),
      _key('%', onTap: _percent, operator: true),
      _key('÷', onTap: () => _chooseOperator('÷'), operator: true),
      _key('7', onTap: () => _input('7')),
      _key('8', onTap: () => _input('8')),
      _key('9', onTap: () => _input('9')),
      _key('×', onTap: () => _chooseOperator('×'), operator: true),
      _key('4', onTap: () => _input('4')),
      _key('5', onTap: () => _input('5')),
      _key('6', onTap: () => _input('6')),
      _key('−', onTap: () => _chooseOperator('−'), operator: true),
      _key('1', onTap: () => _input('1')),
      _key('2', onTap: () => _input('2')),
      _key('3', onTap: () => _input('3')),
      _key('+', onTap: () => _chooseOperator('+'), operator: true),
      _key('0', onTap: () => _input('0')),
      _key('.', onTap: () => _input('.')),
      _key('=', onTap: _equals, accent: true),
    ];
    return Scaffold(
      backgroundColor: const Color(0xFFF3F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3F8FC),
        title: const Text('Quick Tools', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [IconButton(tooltip: 'Natijani nusxalash', onPressed: _copyResult, icon: const Icon(Icons.copy_rounded))],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFE4F2FF), Color(0xFFEDEAFF)], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(25)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              const Text('HISOB-KITOB', style: TextStyle(color: Color(0xFF66849B), letterSpacing: 1.5, fontSize: 10, fontWeight: FontWeight.w800)),
              const SizedBox(height: 17),
              SizedBox(width: double.infinity, child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: AnimatedSwitcher(duration: const Duration(milliseconds: 160), child: Text(_display, key: ValueKey(_display), style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: Color(0xFF172B3A)))),
              )),
              if (_pendingOperator != null) ...[
                const SizedBox(height: 7),
                Text(_format(_storedValue ?? 0) + ' ' + _pendingOperator!, style: const TextStyle(color: Color(0xFF66849B), fontWeight: FontWeight.w700)),
              ],
            ]),
          ),
          const SizedBox(height: 17),
          GridView.count(crossAxisCount: 4, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.12, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), children: keys),
          const SizedBox(height: 14),
          const Text('Hisob-kitob qurilmangizda bajariladi. Natijani yuqoridagi nusxalash tugmasi bilan oling.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF8093A1), fontSize: 11, height: 1.45)),
        ],
      ),
    );
  }
}
