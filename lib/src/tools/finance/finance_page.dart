import 'package:flutter/material.dart';

import '../../engine/expression_engine.dart';
import '../../l10n/app_localizations.dart';
import 'finance.dart';

class FinancePage extends StatelessWidget {
  const FinancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.t('finance')),
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: l.t('loan')),
              Tab(text: l.t('compound')),
              Tab(text: l.t('margin')),
              Tab(text: l.t('discountTax')),
              Tab(text: l.t('savings')),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _LoanTab(),
            _CompoundTab(),
            _MarginTab(),
            _DiscountTab(),
            _SavingsTab(),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field(this.label, this.controller, {this.onChanged});
  final String label;
  final TextEditingController controller;
  final VoidCallback? onChanged;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        onChanged: (_) => onChanged?.call(),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard(this.rows);
  final List<(String, String)> rows;
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final r in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(r.$1, style: Theme.of(context).textTheme.bodyMedium),
                    Text(r.$2,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

double _n(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;

class _LoanTab extends StatefulWidget {
  const _LoanTab();
  @override
  State<_LoanTab> createState() => _LoanTabState();
}

class _LoanTabState extends State<_LoanTab> {
  final p = TextEditingController(text: '200000');
  final r = TextEditingController(text: '6');
  final y = TextEditingController(text: '30');
  @override
  Widget build(BuildContext context) {
    final months = (_n(y) * 12).round().clamp(1, 100000);
    final res = loanPayment(principal: _n(p), annualRatePct: _n(r), months: months);
    return ListView(padding: const EdgeInsets.all(16), children: [
      _Field('Principal', p, onChanged: () => setState(() {})),
      _Field('Annual rate %', r, onChanged: () => setState(() {})),
      _Field('Years', y, onChanged: () => setState(() {})),
      _ResultCard([
        ('Monthly payment', formatNumber(res.monthlyPayment)),
        ('Total payment', formatNumber(res.totalPayment)),
        ('Total interest', formatNumber(res.totalInterest)),
      ]),
    ]);
  }
}

class _CompoundTab extends StatefulWidget {
  const _CompoundTab();
  @override
  State<_CompoundTab> createState() => _CompoundTabState();
}

class _CompoundTabState extends State<_CompoundTab> {
  final p = TextEditingController(text: '1000');
  final r = TextEditingController(text: '8');
  final y = TextEditingController(text: '10');
  final c = TextEditingController(text: '100');
  @override
  Widget build(BuildContext context) {
    final res = compoundInterest(
      principal: _n(p),
      annualRatePct: _n(r),
      compoundsPerYear: 12,
      years: _n(y),
      monthlyContribution: _n(c),
    );
    return ListView(padding: const EdgeInsets.all(16), children: [
      _Field('Principal', p, onChanged: () => setState(() {})),
      _Field('Annual rate %', r, onChanged: () => setState(() {})),
      _Field('Years', y, onChanged: () => setState(() {})),
      _Field('Monthly contribution', c, onChanged: () => setState(() {})),
      _ResultCard([
        ('Future value', formatNumber(res.futureValue)),
        ('Contributions', formatNumber(res.totalContributions)),
        ('Interest earned', formatNumber(res.totalInterest)),
      ]),
    ]);
  }
}

class _MarginTab extends StatefulWidget {
  const _MarginTab();
  @override
  State<_MarginTab> createState() => _MarginTabState();
}

class _MarginTabState extends State<_MarginTab> {
  final cost = TextEditingController(text: '80');
  final price = TextEditingController(text: '100');
  @override
  Widget build(BuildContext context) {
    final res = profitMargin(cost: _n(cost), price: _n(price));
    return ListView(padding: const EdgeInsets.all(16), children: [
      _Field('Cost', cost, onChanged: () => setState(() {})),
      _Field('Selling price', price, onChanged: () => setState(() {})),
      _ResultCard([
        ('Profit', formatNumber(res.profit)),
        ('Margin', '${formatNumber(res.marginPct)}%'),
        ('Markup', '${formatNumber(res.markupPct)}%'),
      ]),
    ]);
  }
}

class _DiscountTab extends StatefulWidget {
  const _DiscountTab();
  @override
  State<_DiscountTab> createState() => _DiscountTabState();
}

class _DiscountTabState extends State<_DiscountTab> {
  final price = TextEditingController(text: '100');
  final disc = TextEditingController(text: '20');
  final tax = TextEditingController(text: '10');
  @override
  Widget build(BuildContext context) {
    final res = discountAndTax(price: _n(price), discountPct: _n(disc), taxPct: _n(tax));
    return ListView(padding: const EdgeInsets.all(16), children: [
      _Field('Price', price, onChanged: () => setState(() {})),
      _Field('Discount %', disc, onChanged: () => setState(() {})),
      _Field('Tax %', tax, onChanged: () => setState(() {})),
      _ResultCard([
        ('After discount', formatNumber(res.discounted)),
        ('Tax', formatNumber(res.tax)),
        ('Final price', formatNumber(res.finalPrice)),
        ('You save', formatNumber(res.saved)),
      ]),
    ]);
  }
}

class _SavingsTab extends StatefulWidget {
  const _SavingsTab();
  @override
  State<_SavingsTab> createState() => _SavingsTabState();
}

class _SavingsTabState extends State<_SavingsTab> {
  final target = TextEditingController(text: '10000');
  final initial = TextEditingController(text: '1000');
  final monthly = TextEditingController(text: '250');
  final rate = TextEditingController(text: '4');
  @override
  Widget build(BuildContext context) {
    final res = monthsToReachGoal(
      target: _n(target),
      initial: _n(initial),
      monthlyContribution: _n(monthly),
      annualRatePct: _n(rate),
    );
    final years = res.months ~/ 12;
    final rem = res.months % 12;
    return ListView(padding: const EdgeInsets.all(16), children: [
      _Field('Goal amount', target, onChanged: () => setState(() {})),
      _Field('Starting amount', initial, onChanged: () => setState(() {})),
      _Field('Monthly contribution', monthly, onChanged: () => setState(() {})),
      _Field('Annual rate %', rate, onChanged: () => setState(() {})),
      _ResultCard([
        ('Reachable', res.reachable ? 'Yes' : 'Not within 100 years'),
        ('Months needed', res.reachable ? '${res.months}' : '—'),
        ('That is', res.reachable ? '${years}y ${rem}m' : '—'),
      ]),
    ]);
  }
}
