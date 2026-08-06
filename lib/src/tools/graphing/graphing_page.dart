import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../engine/expression_engine.dart';
import '../../l10n/app_localizations.dart';

class GraphingPage extends StatefulWidget {
  const GraphingPage({super.key});

  @override
  State<GraphingPage> createState() => _GraphingPageState();
}

class _GraphingPageState extends State<GraphingPage> {
  final TextEditingController _fn = TextEditingController(text: 'sin(x)');
  final TextEditingController _min = TextEditingController(text: '-10');
  final TextEditingController _max = TextEditingController(text: '10');
  String? _error;
  List<FlSpot> _spots = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _plot());
  }

  @override
  void dispose() {
    _fn.dispose();
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  void _plot() {
    final engine = ExpressionEngine();
    final xmin = double.tryParse(_min.text.trim()) ?? -10;
    final xmax = double.tryParse(_max.text.trim()) ?? 10;
    if (xmax <= xmin) {
      setState(() => _error = 'Max must be greater than min');
      return;
    }
    const samples = 400;
    final spots = <FlSpot>[];
    try {
      for (var i = 0; i <= samples; i++) {
        final x = xmin + (xmax - xmin) * i / samples;
        final y = engine.evaluate(_fn.text, variables: {'x': x});
        if (y.isFinite && y.abs() < 1e6) spots.add(FlSpot(x, y));
      }
      setState(() {
        _spots = spots;
        _error = spots.isEmpty ? 'No plottable points' : null;
      });
    } on ExpressionException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Invalid function');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.t('graphing'))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _fn,
              decoration: InputDecoration(
                labelText: 'f(x) =',
                border: const OutlineInputBorder(),
                errorText: _error,
                suffixIcon: IconButton(icon: const Icon(Icons.show_chart), onPressed: _plot),
              ),
              onSubmitted: (_) => _plot(),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _min,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  decoration: const InputDecoration(labelText: 'x min', border: OutlineInputBorder()),
                  onChanged: (_) => _plot(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _max,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  decoration: const InputDecoration(labelText: 'x max', border: OutlineInputBorder()),
                  onChanged: (_) => _plot(),
                ),
              ),
            ]),
            const SizedBox(height: 20),
            Expanded(
              child: _spots.isEmpty
                  ? const Center(child: Text('Enter a function of x'))
                  : LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: true),
                        titlesData: const FlTitlesData(
                          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        borderData: FlBorderData(show: true),
                        lineBarsData: [
                          LineChartBarData(
                            spots: _spots,
                            isCurved: false,
                            dotData: const FlDotData(show: false),
                            barWidth: 2,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
