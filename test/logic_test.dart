import 'package:flutter_test/flutter_test.dart';
import 'package:calculator_app/src/tools/units/unit_data.dart';
import 'package:calculator_app/src/tools/finance/finance.dart';
import 'package:calculator_app/src/tools/programmer/programmer.dart';
import 'package:calculator_app/src/tools/health/health.dart';
import 'package:calculator_app/src/tools/date/date_calc.dart';

UnitCategory _cat(String id) => kUnitCategories.firstWhere((c) => c.id == id);

void main() {
  group('unit converter', () {
    test('length', () {
      expect(convertUnit(_cat('length'), 1, 'km', 'm'), closeTo(1000, 1e-9));
      expect(convertUnit(_cat('length'), 1, 'mi', 'km'), closeTo(1.609344, 1e-6));
      expect(convertUnit(_cat('length'), 12, 'in', 'ft'), closeTo(1, 1e-9));
    });
    test('temperature (affine)', () {
      expect(convertUnit(_cat('temperature'), 100, 'c', 'f'), closeTo(212, 1e-9));
      expect(convertUnit(_cat('temperature'), 32, 'f', 'c'), closeTo(0, 1e-9));
      expect(convertUnit(_cat('temperature'), 0, 'c', 'k'), closeTo(273.15, 1e-9));
    });
    test('data', () {
      expect(convertUnit(_cat('data'), 1, 'kib', 'b'), closeTo(1024, 1e-9));
      expect(convertUnit(_cat('data'), 8, 'bit', 'b'), closeTo(1, 1e-9));
    });
    test('all 10 categories present', () {
      expect(kUnitCategories.length, 10);
    });
  });

  group('finance', () {
    test('loan payment', () {
      final r = loanPayment(principal: 200000, annualRatePct: 6, months: 360);
      expect(r.monthlyPayment, closeTo(1199.10, 0.5));
      expect(r.totalInterest, greaterThan(200000));
    });
    test('zero-interest loan', () {
      final r = loanPayment(principal: 1200, annualRatePct: 0, months: 12);
      expect(r.monthlyPayment, closeTo(100, 1e-9));
    });
    test('compound interest', () {
      final r = compoundInterest(
          principal: 1000, annualRatePct: 10, compoundsPerYear: 1, years: 2);
      expect(r.futureValue, closeTo(1210, 1e-6));
    });
    test('profit margin', () {
      final r = profitMargin(cost: 80, price: 100);
      expect(r.profit, 20);
      expect(r.marginPct, closeTo(20, 1e-9));
      expect(r.markupPct, closeTo(25, 1e-9));
    });
    test('discount and tax', () {
      final r = discountAndTax(price: 100, discountPct: 20, taxPct: 10);
      expect(r.discounted, closeTo(80, 1e-9));
      expect(r.finalPrice, closeTo(88, 1e-9));
      expect(r.saved, closeTo(20, 1e-9));
    });
    test('savings goal', () {
      final r = monthsToReachGoal(
          target: 1200, initial: 0, monthlyContribution: 100, annualRatePct: 0);
      expect(r.reachable, isTrue);
      expect(r.months, 12);
    });
  });

  group('programmer', () {
    test('base parse/format', () {
      expect(formatInBase(BigInt.from(255), NumBase.hex), 'FF');
      expect(formatInBase(BigInt.from(10), NumBase.bin), '1010');
      expect(parseInBase('FF', NumBase.hex), BigInt.from(255));
      expect(parseInBase('1010', NumBase.bin), BigInt.from(10));
      expect(parseInBase('xyz', NumBase.hex), isNull);
    });
    test('bitwise', () {
      expect(bitwiseAnd(BigInt.from(12), BigInt.from(10)), BigInt.from(8));
      expect(bitwiseOr(BigInt.from(12), BigInt.from(10)), BigInt.from(14));
      expect(bitwiseXor(BigInt.from(12), BigInt.from(10)), BigInt.from(6));
      expect(shiftLeft(BigInt.one, 4), BigInt.from(16));
      expect(popCount(BigInt.from(7)), 3);
    });
  });

  group('health', () {
    test('bmi', () {
      final v = bmi(weightKg: 70, heightCm: 175);
      expect(v, closeTo(22.86, 0.01));
      expect(bmiCategory(v), 'Normal');
    });
    test('bmr male', () {
      final v = bmr(sex: Sex.male, weightKg: 80, heightCm: 180, ageYears: 30);
      expect(v, closeTo(1780, 1));
    });
  });

  group('date', () {
    test('difference', () {
      final d = dateDifference(DateTime(2020, 1, 1), DateTime(2023, 3, 15));
      expect(d.years, 3);
      expect(d.months, 2);
      expect(d.days, 14);
      expect(d.totalDays, greaterThan(1000));
    });
    test('add', () {
      final r = addToDate(DateTime(2024, 1, 31), months: 1);
      expect(r.year, 2024);
      // 2024-02-31 normalises to early March.
      expect(r.month, 3);
    });
  });
}
