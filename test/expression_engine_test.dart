import 'package:flutter_test/flutter_test.dart';
import 'package:calculator_app/src/engine/angle_mode.dart';
import 'package:calculator_app/src/engine/expression_engine.dart';

void main() {
  final engine = ExpressionEngine();

  double eval(String s, {AngleMode mode = AngleMode.radians, Map<String, double> vars = const {}}) =>
      ExpressionEngine(angleMode: mode).evaluate(s, variables: vars);

  group('basic arithmetic', () {
    test('addition and precedence', () {
      expect(engine.evaluate('7 + 3'), 10);
      expect(engine.evaluate('2 + 3 * 4'), 14);
      expect(engine.evaluate('(2 + 3) * 4'), 20);
      expect(engine.evaluate('8 / 2 - 1'), 3);
    });

    test('unary minus', () {
      expect(engine.evaluate('-5 + 2'), -3);
      expect(engine.evaluate('3 * -2'), -6);
      expect(engine.evaluate('-(4 + 1)'), -5);
    });

    test('powers are right associative', () {
      expect(engine.evaluate('2 ^ 3'), 8);
      expect(engine.evaluate('2 ^ 3 ^ 2'), 512);
      expect(engine.evaluate('-2 ^ 2'), -4); // -(2^2)
    });

    test('division by zero throws', () {
      expect(() => engine.evaluate('1 / 0'), throwsA(isA<ExpressionException>()));
    });
  });

  group('postfix operators', () {
    test('percent', () {
      expect(engine.evaluate('50%'), 0.5);
      expect(engine.evaluate('200 * 10%'), 20);
    });

    test('factorial', () {
      expect(engine.evaluate('5!'), 120);
      expect(engine.evaluate('0!'), 1);
      expect(() => engine.evaluate('(-1)!'), throwsA(isA<ExpressionException>()));
    });
  });

  group('implicit multiplication', () {
    test('number before paren and constant', () {
      expect(engine.evaluate('2(3)'), 6);
      expect(engine.evaluate('2(3)(4)'), 24);
      expect(eval('2pi'), closeTo(6.283185, 1e-5));
    });
  });

  group('scientific functions', () {
    test('trig respects angle mode', () {
      expect(eval('sin(90)', mode: AngleMode.degrees), closeTo(1, 1e-9));
      expect(eval('cos(0)'), closeTo(1, 1e-9));
      expect(eval('sin(pi/2)'), closeTo(1, 1e-9));
    });

    test('logs, roots, exp', () {
      expect(eval('ln(e)'), closeTo(1, 1e-9));
      expect(eval('log2(8)'), closeTo(3, 1e-9));
      expect(eval('log10(1000)'), closeTo(3, 1e-9));
      expect(eval('sqrt(144)'), 12);
      expect(eval('cbrt(27)'), closeTo(3, 1e-9));
      expect(eval('root(81, 4)'), closeTo(3, 1e-9));
    });

    test('constants and helpers', () {
      expect(eval('abs(-7)'), 7);
      expect(eval('max(3, 9)'), 9);
      expect(eval('min(3, 9)'), 3);
      expect(eval('gcd(12, 18)'), 6);
    });
  });

  group('variables (graphing)', () {
    test('evaluates f(x)', () {
      expect(eval('x^2 + 1', vars: {'x': 3}), 10);
      expect(eval('2*x + 5', vars: {'x': -2}), 1);
      expect(eval('sin(x)', vars: {'x': 0}), closeTo(0, 1e-9));
    });

    test('unknown symbol throws', () {
      expect(() => engine.evaluate('y + 1'), throwsA(isA<ExpressionException>()));
    });
  });

  group('formatNumber', () {
    test('trims and formats', () {
      expect(formatNumber(10.0), '10');
      expect(formatNumber(1.5), '1.5');
      expect(formatNumber(0), '0');
      expect(formatNumber(1 / 3), startsWith('0.333333'));
    });
  });
}
