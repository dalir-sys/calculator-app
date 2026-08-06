import 'package:flutter/material.dart';

import '../../engine/expression_engine.dart';
import '../../l10n/app_localizations.dart';
import 'unit_data.dart';

class UnitConverterPage extends StatefulWidget {
  const UnitConverterPage({super.key});

  @override
  State<UnitConverterPage> createState() => _UnitConverterPageState();
}

class _UnitConverterPageState extends State<UnitConverterPage> {
  UnitCategory _category = kUnitCategories.first;
  late String _from = _category.units.first.id;
  late String _to = _category.units[1].id;
  final TextEditingController _input = TextEditingController(text: '1');

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _selectCategory(UnitCategory c) {
    setState(() {
      _category = c;
      _from = c.units.first.id;
      _to = c.units.length > 1 ? c.units[1].id : c.units.first.id;
    });
  }

  String get _result {
    final value = double.tryParse(_input.text.trim());
    if (value == null) return '—';
    final out = convertUnit(_category, value, _from, _to);
    return formatNumber(out);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.t('units'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            children: kUnitCategories
                .map((c) => ChoiceChip(
                      label: Text(c.name),
                      selected: c.id == _category.id,
                      onSelected: (_) => _selectCategory(c),
                    ))
                .toList(),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _input,
            keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
            decoration: InputDecoration(labelText: l.t('amount'), border: const OutlineInputBorder()),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _unitDropdown(l.t('from'), _from, (v) => setState(() => _from = v))),
              IconButton(
                icon: const Icon(Icons.swap_horiz),
                onPressed: () => setState(() {
                  final t = _from;
                  _from = _to;
                  _to = t;
                }),
              ),
              Expanded(child: _unitDropdown(l.t('to'), _to, (v) => setState(() => _to = v))),
            ],
          ),
          const SizedBox(height: 32),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.t('result'), style: Theme.of(context).textTheme.labelMedium),
                  const SizedBox(height: 8),
                  Text(
                    '$_result ${_category.byId(_to).symbol}',
                    key: const Key('unitResult'),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _unitDropdown(String label, String value, ValueChanged<String> onChanged) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: value,
          items: _category.units
              .map((u) => DropdownMenuItem(value: u.id, child: Text('${u.name} (${u.symbol})')))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}
