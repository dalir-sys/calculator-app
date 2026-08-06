import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import 'date_calc.dart';

class DatePage extends StatefulWidget {
  const DatePage({super.key});

  @override
  State<DatePage> createState() => _DatePageState();
}

class _DatePageState extends State<DatePage> {
  DateTime _start = DateTime.now();
  DateTime _end = DateTime.now().add(const Duration(days: 90));
  DateTime _base = DateTime.now();
  int _addYears = 0, _addMonths = 1, _addDays = 0;

  final _fmt = DateFormat('yyyy-MM-dd');

  Future<DateTime?> _pick(DateTime initial) => showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: DateTime(1900),
        lastDate: DateTime(2200),
      );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final diff = dateDifference(_start, _end);
    final added = addToDate(_base, years: _addYears, months: _addMonths, days: _addDays);
    return Scaffold(
      appBar: AppBar(title: Text(l.t('date'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Difference between dates', style: Theme.of(context).textTheme.titleMedium),
          _dateTile('Start', _start, (d) => setState(() => _start = d)),
          _dateTile('End', _end, (d) => setState(() => _end = d)),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${diff.years}y ${diff.months}m ${diff.days}d',
                      key: const Key('dateDiff'),
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text('${diff.totalDays} days total'),
                ],
              ),
            ),
          ),
          const Divider(height: 40),
          Text('Add / subtract', style: Theme.of(context).textTheme.titleMedium),
          _dateTile('Base date', _base, (d) => setState(() => _base = d)),
          Row(children: [
            Expanded(child: _stepper('Years', _addYears, (v) => setState(() => _addYears = v))),
            Expanded(child: _stepper('Months', _addMonths, (v) => setState(() => _addMonths = v))),
            Expanded(child: _stepper('Days', _addDays, (v) => setState(() => _addDays = v))),
          ]),
          Card(
            child: ListTile(
              title: const Text('Result date'),
              trailing: Text(_fmt.format(added),
                  key: const Key('dateAdd'),
                  style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateTile(String label, DateTime value, ValueChanged<DateTime> onChanged) {
    return Card(
      child: ListTile(
        title: Text(label),
        subtitle: Text(_fmt.format(value)),
        trailing: const Icon(Icons.calendar_today),
        onTap: () async {
          final d = await _pick(value);
          if (d != null) onChanged(d);
        },
      ),
    );
  }

  Widget _stepper(String label, int value, ValueChanged<int> onChanged) {
    return Column(
      children: [
        Text(label),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(onPressed: () => onChanged(value - 1), icon: const Icon(Icons.remove)),
            Text('$value'),
            IconButton(onPressed: () => onChanged(value + 1), icon: const Icon(Icons.add)),
          ],
        ),
      ],
    );
  }
}
