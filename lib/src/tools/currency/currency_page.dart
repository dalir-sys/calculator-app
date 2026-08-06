import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../engine/expression_engine.dart';
import '../../l10n/app_localizations.dart';

/// Currency converter. Attempts to load live USD-based rates from a free,
/// key-less endpoint and falls back to bundled offline rates when the network
/// is unavailable (e.g. blocked by CORS on web or offline on device).
class CurrencyPage extends StatefulWidget {
  const CurrencyPage({super.key});

  @override
  State<CurrencyPage> createState() => _CurrencyPageState();
}

class _CurrencyPageState extends State<CurrencyPage> {
  // Approximate offline fallback rates relative to 1 USD.
  static const Map<String, double> _fallback = {
    'USD': 1, 'EUR': 0.92, 'GBP': 0.79, 'JPY': 150, 'CNY': 7.2,
    'IRR': 42000, 'CAD': 1.36, 'AUD': 1.52, 'CHF': 0.88, 'INR': 83,
    'TRY': 32, 'AED': 3.67, 'RUB': 92, 'BRL': 5.1,
  };

  Map<String, double> _rates = Map.of(_fallback);
  bool _live = false;
  bool _loading = false;
  String _from = 'USD';
  String _to = 'EUR';
  final TextEditingController _input = TextEditingController(text: '100');

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    try {
      final res = await http
          .get(Uri.parse('https://open.er-api.com/v6/latest/USD'))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final rates = (data['rates'] as Map<String, dynamic>?) ?? {};
        final parsed = <String, double>{};
        for (final code in _fallback.keys) {
          final v = rates[code];
          if (v is num) parsed[code] = v.toDouble();
        }
        if (parsed.length >= 2) {
          setState(() {
            _rates = {..._fallback, ...parsed};
            _live = true;
          });
        }
      }
    } catch (_) {
      // Keep fallback rates.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String get _result {
    final value = double.tryParse(_input.text.trim());
    if (value == null) return '—';
    final rf = _rates[_from] ?? 1;
    final rt = _rates[_to] ?? 1;
    return formatNumber(value / rf * rt);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final codes = _rates.keys.toList()..sort();
    return Scaffold(
      appBar: AppBar(
        title: Text(l.t('currency')),
        actions: [
          IconButton(
            icon: _loading
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.refresh),
            tooltip: l.t('refresh'),
            onPressed: _loading ? null : _refresh,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!_live)
            Card(
              color: Theme.of(context).colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(l.t('offlineRates'),
                    style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer)),
              ),
            )
          else
            Card(
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Live rates loaded'),
              ),
            ),
          const SizedBox(height: 16),
          TextField(
            controller: _input,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: l.t('amount'), border: const OutlineInputBorder()),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _codeDropdown(l.t('from'), _from, codes, (v) => setState(() => _from = v))),
              IconButton(
                icon: const Icon(Icons.swap_horiz),
                onPressed: () => setState(() {
                  final t = _from;
                  _from = _to;
                  _to = t;
                }),
              ),
              Expanded(child: _codeDropdown(l.t('to'), _to, codes, (v) => setState(() => _to = v))),
            ],
          ),
          const SizedBox(height: 28),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.t('result'), style: Theme.of(context).textTheme.labelMedium),
                  const SizedBox(height: 8),
                  Text('$_result $_to',
                      key: const Key('currencyResult'),
                      style: Theme.of(context).textTheme.headlineMedium),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _codeDropdown(String label, String value, List<String> codes, ValueChanged<String> onChanged) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: value,
          items: codes.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}
