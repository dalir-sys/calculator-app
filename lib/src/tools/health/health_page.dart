import 'package:flutter/material.dart';

import '../../engine/expression_engine.dart';
import '../../l10n/app_localizations.dart';
import 'health.dart';

class HealthPage extends StatefulWidget {
  const HealthPage({super.key});

  @override
  State<HealthPage> createState() => _HealthPageState();
}

class _HealthPageState extends State<HealthPage> {
  final weight = TextEditingController(text: '70');
  final height = TextEditingController(text: '175');
  final age = TextEditingController(text: '30');
  Sex _sex = Sex.male;
  Activity _activity = Activity.moderate;

  double _n(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final w = _n(weight), h = _n(height);
    final bmiValue = h > 0 ? bmi(weightKg: w, heightCm: h) : 0.0;
    final bmrValue = bmr(sex: _sex, weightKg: w, heightCm: h, ageYears: _n(age).round());
    final calories = dailyCalories(
        sex: _sex, weightKg: w, heightCm: h, ageYears: _n(age).round(), activity: _activity);
    final ideal = idealWeight(sex: _sex, heightCm: h);

    Widget field(String label, TextEditingController c) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextField(
            controller: c,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
            onChanged: (_) => setState(() {}),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l.t('health'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          field('Weight (kg)', weight),
          field('Height (cm)', height),
          field('Age (years)', age),
          SegmentedButton<Sex>(
            segments: const [
              ButtonSegment(value: Sex.male, label: Text('Male')),
              ButtonSegment(value: Sex.female, label: Text('Female')),
            ],
            selected: {_sex},
            onSelectionChanged: (s) => setState(() => _sex = s.first),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<Activity>(
            initialValue: _activity,
            decoration: const InputDecoration(labelText: 'Activity level', border: OutlineInputBorder()),
            items: Activity.values
                .map((a) => DropdownMenuItem(value: a, child: Text(a.label)))
                .toList(),
            onChanged: (v) => setState(() => _activity = v ?? _activity),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('BMI', style: Theme.of(context).textTheme.titleMedium),
                      Text('${formatNumber(bmiValue)}  (${bmiCategory(bmiValue)})',
                          key: const Key('bmi'),
                          style: Theme.of(context).textTheme.titleMedium),
                    ],
                  ),
                  const Divider(),
                  _row('BMR', '${formatNumber(bmrValue)} kcal/day'),
                  _row('Daily calories', '${formatNumber(calories)} kcal/day'),
                  _row('Ideal weight', '${formatNumber(ideal)} kg'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String a, String b) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text(a), Text(b, style: const TextStyle(fontWeight: FontWeight.bold))],
        ),
      );
}
