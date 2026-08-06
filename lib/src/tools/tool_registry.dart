import 'package:flutter/material.dart';

import 'calculator/calculator_page.dart';
import 'currency/currency_page.dart';
import 'date/date_page.dart';
import 'finance/finance_page.dart';
import 'graphing/graphing_page.dart';
import 'health/health_page.dart';
import 'history/history_page.dart';
import 'percentage/percentage_page.dart';
import 'programmer/programmer_page.dart';
import 'units/unit_converter_page.dart';

class ToolInfo {
  const ToolInfo(this.id, this.titleKey, this.icon, this.builder);
  final String id;
  final String titleKey;
  final IconData icon;
  final WidgetBuilder builder;
}

const List<ToolInfo> kTools = [
  ToolInfo('calculator', 'calculator', Icons.calculate, _calc),
  ToolInfo('scientific', 'scientific', Icons.functions, _sci),
  ToolInfo('programmer', 'programmer', Icons.memory, _prog),
  ToolInfo('graphing', 'graphing', Icons.show_chart, _graph),
  ToolInfo('units', 'units', Icons.straighten, _units),
  ToolInfo('currency', 'currency', Icons.attach_money, _currency),
  ToolInfo('finance', 'finance', Icons.account_balance, _finance),
  ToolInfo('date', 'date', Icons.event, _date),
  ToolInfo('percentage', 'percentage', Icons.percent, _pct),
  ToolInfo('health', 'health', Icons.monitor_heart, _health),
  ToolInfo('history', 'history', Icons.history, _history),
];

Widget _calc(BuildContext c) => const _CalcScaffold();
Widget _sci(BuildContext c) => const _CalcScaffold(scientific: true);
Widget _prog(BuildContext c) => const ProgrammerPage();
Widget _graph(BuildContext c) => const GraphingPage();
Widget _units(BuildContext c) => const UnitConverterPage();
Widget _currency(BuildContext c) => const CurrencyPage();
Widget _finance(BuildContext c) => const FinancePage();
Widget _date(BuildContext c) => const DatePage();
Widget _pct(BuildContext c) => const PercentagePage();
Widget _health(BuildContext c) => const HealthPage();
Widget _history(BuildContext c) => const HistoryPage();

/// The calculator tool needs an AppBar wrapper since [CalculatorPage] is a bare
/// body (it is also embedded directly on the home screen).
class _CalcScaffold extends StatelessWidget {
  const _CalcScaffold({this.scientific = false});
  final bool scientific;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(scientific ? 'Scientific' : 'Calculator')),
      body: SafeArea(child: CalculatorPage(scientific: scientific)),
    );
  }
}
