import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../engine/angle_mode.dart';
import '../../engine/expression_engine.dart';
import '../../l10n/app_localizations.dart';
import '../../state/history_controller.dart';
import '../../state/memory_controller.dart';
import '../../state/settings_controller.dart';
import '../../widgets/calc_button.dart';
import '../history/history_page.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key, this.scientific = false});
  final bool scientific;

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  final FocusNode _focus = FocusNode();
  String _expr = '';
  String _preview = '';
  String? _error;
  late bool _sci = widget.scientific;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  ExpressionEngine get _engine =>
      ExpressionEngine(angleMode: context.read<SettingsController>().angleMode);

  void _insert(String s) {
    setState(() {
      _expr += s;
      _error = null;
      _updatePreview();
    });
  }

  void _updatePreview() {
    if (_expr.trim().isEmpty) {
      _preview = '';
      return;
    }
    try {
      _preview = formatNumber(_engine.evaluate(_expr));
    } catch (_) {
      _preview = '';
    }
  }

  void _clear() {
    setState(() {
      _expr = '';
      _preview = '';
      _error = null;
    });
  }

  void _backspace() {
    if (_expr.isEmpty) return;
    setState(() {
      _expr = _expr.substring(0, _expr.length - 1);
      _error = null;
      _updatePreview();
    });
  }

  void _equals() {
    if (_expr.trim().isEmpty) return;
    try {
      final value = _engine.evaluate(_expr);
      final result = formatNumber(value);
      context.read<HistoryController>().add(expression: _expr, result: result);
      setState(() {
        _expr = result;
        _preview = '';
        _error = null;
      });
    } on ExpressionException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Error');
    }
  }

  double? get _currentValue {
    try {
      return _engine.evaluate(_expr.isEmpty ? '0' : _expr);
    } catch (_) {
      return null;
    }
  }

  void _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    final ch = event.character;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.numpadEnter) {
      _equals();
      return;
    }
    if (key == LogicalKeyboardKey.backspace) {
      _backspace();
      return;
    }
    if (key == LogicalKeyboardKey.escape) {
      _clear();
      return;
    }
    if (ch != null && ch.isNotEmpty && '0123456789.+-*/()^%!'.contains(ch)) {
      _insert(ch);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return KeyboardListener(
      focusNode: _focus,
      onKeyEvent: _onKey,
      child: Column(
        children: [
          _buildDisplay(context),
          _memoryBar(context),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  if (_sci) _scientificPad(),
                  _basicPad(l),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisplay(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      alignment: AlignmentDirectional.centerEnd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: AppLocalizations.of(context).t('history'),
                icon: const Icon(Icons.history),
                onPressed: () async {
                  final expr = await Navigator.of(context).push<String>(
                    MaterialPageRoute(builder: (_) => const HistoryPage()),
                  );
                  if (expr != null && mounted) {
                    setState(() {
                      _expr = expr;
                      _updatePreview();
                    });
                  }
                },
              ),
              const Spacer(),
              TextButton(
                onPressed: () => context.read<SettingsController>().cycleAngleMode(),
                child: Text(context.watch<SettingsController>().angleMode.label),
              ),
              IconButton(
                tooltip: _sci ? 'Basic' : AppLocalizations.of(context).t('scientific'),
                icon: Icon(_sci ? Icons.calculate_outlined : Icons.functions),
                onPressed: () => setState(() => _sci = !_sci),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SelectableText(
            _expr.isEmpty ? '0' : _expr,
            key: const Key('expr'),
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w400),
          ),
          const SizedBox(height: 4),
          Text(
            _error ?? (_preview.isNotEmpty ? '= $_preview' : ''),
            key: const Key('preview'),
            style: TextStyle(
              fontSize: 22,
              color: _error != null ? scheme.error : scheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _memoryBar(BuildContext context) {
    final memory = context.watch<MemoryController>();
    Widget btn(String label, VoidCallback onTap) => TextButton(
          onPressed: onTap,
          child: Text(label),
        );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (memory.hasValue)
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Text('M = ${formatNumber(memory.value)}',
                  style: Theme.of(context).textTheme.bodySmall),
            )
          else
            const SizedBox.shrink(),
          Row(
            children: [
              btn('MC', () => context.read<MemoryController>().memClear()),
              btn('MR', () {
                final v = context.read<MemoryController>().value;
                _insert(formatNumber(v));
              }),
              btn('M+', () {
                final v = _currentValue;
                if (v != null) context.read<MemoryController>().memAdd(v);
              }),
              btn('M-', () {
                final v = _currentValue;
                if (v != null) context.read<MemoryController>().memSubtract(v);
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _scientificPad() {
    Widget f(String label, String insert, {CalcButtonKind kind = CalcButtonKind.function}) =>
        CalcButton(label: label, kind: kind, fontSize: 18, onTap: () => _insert(insert));
    return Column(
      children: [
        Row(children: [
          f('sin', 'sin('),
          f('cos', 'cos('),
          f('tan', 'tan('),
          f('π', 'pi'),
          f('e', 'e'),
        ]),
        Row(children: [
          f('ln', 'ln('),
          f('log', 'log10('),
          f('√', 'sqrt('),
          f('x²', '^2'),
          f('xʸ', '^'),
        ]),
        Row(children: [
          f('(', '('),
          f(')', ')'),
          f('x!', '!'),
          f('1/x', 'inv('),
          f('%', '%'),
        ]),
      ],
    );
  }

  Widget _basicPad(AppLocalizations l) {
    return Column(
      children: [
        Row(children: [
          CalcButton(label: 'C', kind: CalcButtonKind.accent, onTap: _clear),
          CalcButton(label: '⌫', kind: CalcButtonKind.accent, onTap: _backspace),
          CalcButton(label: '(', kind: CalcButtonKind.function, onTap: () => _insert('(')),
          CalcButton(label: ')', kind: CalcButtonKind.function, onTap: () => _insert(')')),
          CalcButton(label: '÷', kind: CalcButtonKind.operator, onTap: () => _insert('/')),
        ]),
        Row(children: [
          CalcButton(label: '7', onTap: () => _insert('7')),
          CalcButton(label: '8', onTap: () => _insert('8')),
          CalcButton(label: '9', onTap: () => _insert('9')),
          CalcButton(label: '×', kind: CalcButtonKind.operator, onTap: () => _insert('*')),
          CalcButton(label: '−', kind: CalcButtonKind.operator, onTap: () => _insert('-')),
        ]),
        Row(children: [
          CalcButton(label: '4', onTap: () => _insert('4')),
          CalcButton(label: '5', onTap: () => _insert('5')),
          CalcButton(label: '6', onTap: () => _insert('6')),
          CalcButton(label: '+', kind: CalcButtonKind.operator, onTap: () => _insert('+')),
          CalcButton(label: '^', kind: CalcButtonKind.function, onTap: () => _insert('^')),
        ]),
        Row(children: [
          CalcButton(label: '1', onTap: () => _insert('1')),
          CalcButton(label: '2', onTap: () => _insert('2')),
          CalcButton(label: '3', onTap: () => _insert('3')),
          CalcButton(label: '%', kind: CalcButtonKind.function, onTap: () => _insert('%')),
          CalcButton(label: '!', kind: CalcButtonKind.function, onTap: () => _insert('!')),
        ]),
        Row(children: [
          CalcButton(label: '0', flex: 2, onTap: () => _insert('0')),
          CalcButton(label: '.', onTap: () => _insert('.')),
          CalcButton(
              label: '=',
              kind: CalcButtonKind.operator,
              flex: 2,
              onTap: _equals),
        ]),
      ],
    );
  }
}
