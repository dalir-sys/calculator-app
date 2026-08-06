import 'package:flutter/material.dart';

import '../../engine/expression_engine.dart';
import '../../l10n/app_localizations.dart';

class PercentagePage extends StatefulWidget {
  const PercentagePage({super.key});

  @override
  State<PercentagePage> createState() => _PercentagePageState();
}

class _PercentagePageState extends State<PercentagePage> {
  final a = TextEditingController(text: '25');
  final b = TextEditingController(text: '200');
  final oldV = TextEditingController(text: '80');
  final newV = TextEditingController(text: '100');

  double _n(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pctOf = _n(a) / 100 * _n(b);
    final isWhatPct = _n(b) == 0 ? 0.0 : _n(a) / _n(b) * 100;
    final change = _n(oldV) == 0 ? 0.0 : (_n(newV) - _n(oldV)) / _n(oldV) * 100;
    Widget field(String label, TextEditingController c) => Expanded(
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: TextField(
              controller: c,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
              onChanged: (_) => setState(() {}),
            ),
          ),
        );
    Widget card(String title, String value, Key key) => Card(
          child: ListTile(
            title: Text(title),
            trailing: Text(value, key: key, style: Theme.of(context).textTheme.titleLarge),
          ),
        );
    return Scaffold(
      appBar: AppBar(title: Text(l.t('percentage'))),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Row(children: [field('X %', a), field('of Y', b)]),
          card('X% of Y', formatNumber(pctOf), const Key('pctOf')),
          card('X is what % of Y', '${formatNumber(isWhatPct)}%', const Key('pctIsWhat')),
          const Divider(height: 32),
          Row(children: [field('Old value', oldV), field('New value', newV)]),
          card('Percentage change', '${formatNumber(change)}%', const Key('pctChange')),
        ],
      ),
    );
  }
}
