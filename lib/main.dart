import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ماشین‌حساب',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF1C1C1E),
        useMaterial3: true,
      ),
      home: const CalculatorScreen(),
    );
  }
}

enum Op { add, sub, mul, div, none }

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _display = '0';
  double _left = 0;
  double _right = 0;
  Op _op = Op.none;
  bool _newNumber = true;
  bool _percent = false;
  String _history = '';

  void _inputDigit(String d) {
    setState(() {
      if (_newNumber) {
        _display = d == '.' ? '0.' : d;
        _newNumber = false;
      } else if (d == '.') {
        if (!_display.contains('.')) _display += '.';
      } else {
        if (_display.replaceAll(RegExp(r'[.\-]'), '').length < 14) {
          _display += d;
        }
      }
    });
  }

  void _setOp(Op op) {
    if (_op != Op.none && !_newNumber) {
      _compute();
    }
    setState(() {
      _left = double.tryParse(_display) ?? 0;
      _op = op;
      _newNumber = true;
      _percent = false;
      _history = _left.toString() + _opSymbol(op);
    });
  }

  String _opSymbol(Op op) {
    switch (op) {
      case Op.add:
        return ' +';
      case Op.sub:
        return ' −';
      case Op.mul:
        return ' ×';
      case Op.div:
        return ' ÷';
      case Op.none:
        return '';
    }
  }

  double _apply(double a, Op op, double b) {
    switch (op) {
      case Op.add:
        return a + b;
      case Op.sub:
        return a - b;
      case Op.mul:
        return a * b;
      case Op.div:
        return b == 0 ? double.nan : a / b;
      case Op.none:
        return b;
    }
  }

  void _compute() {
    setState(() {
      if (_op == Op.none) return;
      if (_percent && _op == Op.mul) {
        _right = (double.tryParse(_display) ?? 0) / 100 * _left;
      } else {
        _right = double.tryParse(_display) ?? 0;
      }
      double res = _apply(_left, _op, _right);
      _history = _fmt(_left) + _opSymbol(_op) + ' ' + _fmt(_right) + ' =';
      _display = res.isNaN ? 'خطا' : _fmt(res);
      _op = Op.none;
      _newNumber = true;
      _percent = false;
    });
  }

  String _fmt(double v) {
    if (v == v.roundToDouble()) {
      if (v.abs() >= 1e15) return v.toStringAsExponential(6);
      return v.toInt().toString();
    }
    String s = v.toStringAsPrecision(12);
    if (s.contains('e')) return s;
    if (s.contains('.')) {
      s = s.replaceFirst(RegExp(r'0+$'), '');
      s = s.replaceFirst(RegExp(r'\.$'), '');
    }
    return s;
  }

  void _clear() {
    setState(() {
      _display = '0';
      _left = 0;
      _right = 0;
      _op = Op.none;
      _newNumber = true;
      _percent = false;
      _history = '';
    });
  }

  void _backspace() {
    setState(() {
      if (_newNumber) return;
      if (_display.length > 1) {
        _display = _display.substring(0, _display.length - 1);
      } else {
        _display = '0';
        _newNumber = true;
      }
    });
  }

  void _percentBtn() {
    if (_newNumber && _op != Op.none) return;
    setState(() {
      double v = double.tryParse(_display) ?? 0;
      if (_op == Op.none) {
        _display = _fmt(v / 100);
      } else {
        _percent = true;
      }
    });
  }

  void _toggleSign() {
    setState(() {
      if (_display == '0') return;
      if (_display.startsWith('-')) {
        _display = _display.substring(1);
      } else {
        _display = '-' + _display;
      }
    });
  }

  void _button(String label, Color color, VoidCallback onTap) {
    return;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Display
            Expanded(
              child: Container(
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _history,
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _display,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 72,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Buttons grid
            _buildKeypad(),
          ],
        ),
      ),
    );
  }

  Widget _buildKeypad() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
      child: Column(
        children: [
          Row(children: [
            _opBtn('C', const Color(0xFFA5A5A5), const Color(0xFF000000)),
            _opBtn('()', const Color(0xFFA5A5A5), const Color(0xFF000000), () => _toggleSign()),
            _opBtn('%', const Color(0xFFA5A5A5), const Color(0xFF000000), () => _percentBtn()),
            _opBtn('÷', const Color(0xFFFF9F0A), Colors.white, () => _setOp(Op.div)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            _numBtn('7'),
            _numBtn('8'),
            _numBtn('9'),
            _opBtn('×', const Color(0xFFFF9F0A), Colors.white, () => _setOp(Op.mul)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            _numBtn('4'),
            _numBtn('5'),
            _numBtn('6'),
            _opBtn('−', const Color(0xFFFF9F0A), Colors.white, () => _setOp(Op.sub)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            _numBtn('1'),
            _numBtn('2'),
            _numBtn('3'),
            _opBtn('+', const Color(0xFFFF9F0A), Colors.white, () => _setOp(Op.add)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            _numBtn('0', wide: true),
            _numBtn('.'),
            _opBtn('=', const Color(0xFFFF9F0A), Colors.white, () => _compute()),
          ]),
        ],
      ),
    );
  }

  Widget _numBtn(String d, {bool wide = false}) {
    return Expanded(
      flex: wide ? 2 : 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: SizedBox(
          height: 74,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF333333),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(37),
              ),
            ),
            onPressed: () => _inputDigit(d),
            child: Text(
              d,
              style: const TextStyle(fontSize: 28),
            ),
          ),
        ),
      ),
    );
  }

  Widget _opBtn(String label, Color bg, Color fg, [VoidCallback? onTap]) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: SizedBox(
          height: 74,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: bg,
              foregroundColor: fg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(37),
              ),
            ),
            onPressed: onTap ?? () => _setOp(_opFromLabel(label)),
            child: Text(
              label,
              style: const TextStyle(fontSize: 28),
            ),
          ),
        ),
      ),
    );
  }

  Op _opFromLabel(String label) {
    switch (label) {
      case '+':
        return Op.add;
      case '−':
        return Op.sub;
      case '×':
        return Op.mul;
      case '÷':
        return Op.div;
      default:
        return Op.none;
    }
  }
}
