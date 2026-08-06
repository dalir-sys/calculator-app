import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/calc_button.dart';
import 'programmer.dart';

class ProgrammerPage extends StatefulWidget {
  const ProgrammerPage({super.key});

  @override
  State<ProgrammerPage> createState() => _ProgrammerPageState();
}

class _ProgrammerPageState extends State<ProgrammerPage> {
  NumBase _base = NumBase.dec;
  BigInt _value = BigInt.zero;
  BigInt? _acc;
  String? _op;
  bool _fresh = true;

  void _inputDigit(String d) {
    final digit = BigInt.tryParse(d, radix: 16);
    if (digit == null || digit >= BigInt.from(_base.radix)) return;
    setState(() {
      _value = _fresh ? digit : _value * BigInt.from(_base.radix) + digit;
      _fresh = false;
    });
  }

  void _setOp(String op) {
    setState(() {
      if (_acc != null && _op != null && !_fresh) _apply();
      _acc = _value;
      _op = op;
      _fresh = true;
    });
  }

  void _apply() {
    if (_acc == null || _op == null) return;
    final a = _acc!;
    final b = _value;
    BigInt r;
    switch (_op) {
      case 'AND':
        r = bitwiseAnd(a, b);
        break;
      case 'OR':
        r = bitwiseOr(a, b);
        break;
      case 'XOR':
        r = bitwiseXor(a, b);
        break;
      case '<<':
        r = shiftLeft(a, b.toInt());
        break;
      case '>>':
        r = shiftRight(a, b.toInt());
        break;
      case '+':
        r = a + b;
        break;
      case '-':
        r = a - b;
        break;
      case '*':
        r = a * b;
        break;
      case '/':
        r = b == BigInt.zero ? a : a ~/ b;
        break;
      default:
        r = b;
    }
    _value = r;
    _acc = null;
    _op = null;
    _fresh = true;
  }

  void _equals() => setState(_apply);

  void _not() => setState(() {
        _value = bitwiseNot(_value);
        _fresh = true;
      });

  void _clear() => setState(() {
        _value = BigInt.zero;
        _acc = null;
        _op = null;
        _fresh = true;
      });

  Widget _baseRow(NumBase base) {
    final selected = base == _base;
    return InkWell(
      onTap: () => setState(() {
        _base = base;
        _fresh = true;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        color: selected ? Theme.of(context).colorScheme.primaryContainer : null,
        child: Row(
          children: [
            SizedBox(width: 44, child: Text(base.label, style: const TextStyle(fontWeight: FontWeight.bold))),
            Expanded(
              child: Text(
                formatInBase(_value, base),
                key: Key('base_${base.label}'),
                textAlign: TextAlign.end,
                style: const TextStyle(fontSize: 20, fontFamily: 'monospace'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final maxDigit = _base.radix;
    bool enabled(String d) => (BigInt.tryParse(d, radix: 16) ?? BigInt.from(99)) < BigInt.from(maxDigit);
    Widget digit(String d) => CalcButton(
          label: d,
          onTap: enabled(d) ? () => _inputDigit(d) : () {},
          kind: enabled(d) ? CalcButtonKind.digit : CalcButtonKind.function,
        );
    Widget op(String label, String o) =>
        CalcButton(label: label, kind: CalcButtonKind.operator, fontSize: 18, onTap: () => _setOp(o));
    return Scaffold(
      appBar: AppBar(title: Text(l.t('programmer'))),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(12),
            child: Column(children: NumBase.values.map(_baseRow).toList()),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Row(children: [
                    op('AND', 'AND'),
                    op('OR', 'OR'),
                    op('XOR', 'XOR'),
                    CalcButton(label: 'NOT', kind: CalcButtonKind.function, fontSize: 18, onTap: _not),
                  ]),
                  Row(children: [
                    op('<<', '<<'),
                    op('>>', '>>'),
                    CalcButton(label: 'C', kind: CalcButtonKind.accent, onTap: _clear),
                    CalcButton(label: '=', kind: CalcButtonKind.operator, onTap: _equals),
                  ]),
                  Row(children: [digit('A'), digit('B'), digit('C'), digit('D')]),
                  Row(children: [digit('E'), digit('F'), op('÷', '/'), op('×', '*')]),
                  Row(children: [digit('7'), digit('8'), digit('9'), op('−', '-')]),
                  Row(children: [digit('4'), digit('5'), digit('6'), op('+', '+')]),
                  Row(children: [digit('1'), digit('2'), digit('3'), digit('0')]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
