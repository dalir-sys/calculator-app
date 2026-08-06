import 'dart:math' as math;

/// Pure financial calculation helpers. All rates are given as percentages.

class LoanResult {
  LoanResult(this.monthlyPayment, this.totalPayment, this.totalInterest);
  final double monthlyPayment;
  final double totalPayment;
  final double totalInterest;
}

/// Amortized loan / mortgage payment.
LoanResult loanPayment({
  required double principal,
  required double annualRatePct,
  required int months,
}) {
  if (months <= 0) throw ArgumentError('months must be positive');
  final i = annualRatePct / 100 / 12;
  final double payment;
  if (i == 0) {
    payment = principal / months;
  } else {
    payment = principal * i / (1 - math.pow(1 + i, -months));
  }
  final total = payment * months;
  return LoanResult(payment, total, total - principal);
}

class CompoundResult {
  CompoundResult(this.futureValue, this.totalContributions, this.totalInterest);
  final double futureValue;
  final double totalContributions;
  final double totalInterest;
}

/// Compound interest with optional recurring monthly contributions.
CompoundResult compoundInterest({
  required double principal,
  required double annualRatePct,
  required int compoundsPerYear,
  required double years,
  double monthlyContribution = 0,
}) {
  final i = annualRatePct / 100 / compoundsPerYear;
  final n = (compoundsPerYear * years).round();
  var balance = principal;
  // Contributions are applied monthly; approximate by adding per compounding
  // period the equivalent contribution.
  final contributionPerPeriod = monthlyContribution * 12 / compoundsPerYear;
  for (var p = 0; p < n; p++) {
    balance = balance * (1 + i) + contributionPerPeriod;
  }
  final contributions = principal + contributionPerPeriod * n;
  return CompoundResult(balance, contributions, balance - contributions);
}

class MarginResult {
  MarginResult(this.profit, this.marginPct, this.markupPct);
  final double profit;
  final double marginPct;
  final double markupPct;
}

/// Profit margin and markup from cost and selling price.
MarginResult profitMargin({required double cost, required double price}) {
  final profit = price - cost;
  final margin = price == 0 ? 0.0 : profit / price * 100;
  final markup = cost == 0 ? 0.0 : profit / cost * 100;
  return MarginResult(profit, margin, markup);
}

class DiscountResult {
  DiscountResult(this.discounted, this.tax, this.finalPrice, this.saved);
  final double discounted;
  final double tax;
  final double finalPrice;
  final double saved;
}

/// Applies a discount then a tax to a base price.
DiscountResult discountAndTax({
  required double price,
  double discountPct = 0,
  double taxPct = 0,
}) {
  final discounted = price * (1 - discountPct / 100);
  final tax = discounted * taxPct / 100;
  return DiscountResult(discounted, tax, discounted + tax, price - discounted);
}

class SavingsResult {
  SavingsResult(this.months, this.reachable);
  final int months;
  final bool reachable;
}

/// Number of months required for savings (with monthly compounding) to reach a
/// [target], starting from [initial] and adding [monthlyContribution] each month.
SavingsResult monthsToReachGoal({
  required double target,
  required double initial,
  required double monthlyContribution,
  double annualRatePct = 0,
}) {
  if (initial >= target) return SavingsResult(0, true);
  final i = annualRatePct / 100 / 12;
  var balance = initial;
  var months = 0;
  const maxMonths = 100 * 12;
  while (balance < target && months < maxMonths) {
    balance = balance * (1 + i) + monthlyContribution;
    months++;
    if (monthlyContribution <= 0 && i <= 0) {
      return SavingsResult(0, false);
    }
  }
  return SavingsResult(months, balance >= target);
}
