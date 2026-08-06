import 'dart:math' as math;

import 'angle_mode.dart';

/// Thrown when an expression cannot be parsed or evaluated.
class ExpressionException implements Exception {
  ExpressionException(this.message);
  final String message;
  @override
  String toString() => message;
}

enum _TokType { number, ident, op, lparen, rparen, comma }

class _Token {
  _Token(this.type, this.text, {this.value = 0});
  final _TokType type;
  final String text;
  final double value;
}

/// A small, dependency-free math engine supporting operator precedence,
/// parentheses, unary minus, factorial/percent postfix operators, a library of
/// scientific functions, mathematical constants, and free variables (used by
/// the graphing tool to evaluate `f(x)`).
class ExpressionEngine {
  ExpressionEngine({this.angleMode = AngleMode.radians});

  final AngleMode angleMode;

  static const Map<String, double> _constants = {
    'pi': math.pi,
    'π': math.pi,
    'e': math.e,
    'tau': math.pi * 2,
    'phi': 1.618033988749895,
  };

  // Unicode operators are normalised to ASCII before tokenising.
  static const Map<String, String> _normalise = {
    '×': '*',
    '÷': '/',
    '−': '-',
    '–': '-',
    '·': '*',
    '√': 'sqrt',
    '^': '^',
  };

  /// Evaluates [input] and returns the numeric result.
  double evaluate(String input, {Map<String, double> variables = const {}}) {
    final tokens = _tokenize(input);
    final withImplicit = _insertImplicitMultiplication(tokens);
    final rpn = _toRpn(withImplicit);
    return _evalRpn(rpn, variables);
  }

  List<_Token> _tokenize(String input) {
    var s = input;
    _normalise.forEach((k, v) => s = s.replaceAll(k, v));
    final tokens = <_Token>[];
    var i = 0;
    while (i < s.length) {
      final c = s[i];
      if (c == ' ' || c == '\t' || c == ',' && false) {
        i++;
        continue;
      }
      if (c == ',') {
        tokens.add(_Token(_TokType.comma, ','));
        i++;
        continue;
      }
      if (_isDigit(c) || c == '.') {
        final start = i;
        var seenDot = false;
        while (i < s.length && (_isDigit(s[i]) || s[i] == '.')) {
          if (s[i] == '.') {
            if (seenDot) throw ExpressionException('Malformed number');
            seenDot = true;
          }
          i++;
        }
        final text = s.substring(start, i);
        final value = double.tryParse(text);
        if (value == null) throw ExpressionException('Invalid number "$text"');
        tokens.add(_Token(_TokType.number, text, value: value));
        continue;
      }
      if (_isLetter(c)) {
        final start = i;
        while (i < s.length && (_isLetter(s[i]) || _isDigit(s[i]))) {
          i++;
        }
        tokens.add(_Token(_TokType.ident, s.substring(start, i).toLowerCase()));
        continue;
      }
      if (c == '(') {
        tokens.add(_Token(_TokType.lparen, '('));
        i++;
        continue;
      }
      if (c == ')') {
        tokens.add(_Token(_TokType.rparen, ')'));
        i++;
        continue;
      }
      if ('+-*/^%!'.contains(c)) {
        tokens.add(_Token(_TokType.op, c));
        i++;
        continue;
      }
      throw ExpressionException('Unexpected character "$c"');
    }
    return tokens;
  }

  bool _isDigit(String c) => c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57;
  bool _isLetter(String c) {
    final u = c.codeUnitAt(0);
    return (u >= 65 && u <= 90) || (u >= 97 && u <= 122) || u == 0x3c0; // π
  }

  bool _isFunction(String name) => _arity(name) > 0 || _variadic.contains(name);

  static const Set<String> _variadic = {'log', 'max', 'min', 'gcd', 'root'};

  int _arity(String name) {
    const one = {
      'sin', 'cos', 'tan', 'asin', 'acos', 'atan',
      'sinh', 'cosh', 'tanh', 'ln', 'log2', 'log10',
      'sqrt', 'cbrt', 'exp', 'abs', 'sign', 'round',
      'floor', 'ceil', 'fact', 'deg', 'rad', 'inv',
    };
    if (one.contains(name)) return 1;
    return 0;
  }

  // Inserts implicit multiplication for cases like 2(3), 2pi, (1)(2), 3sin(x).
  List<_Token> _insertImplicitMultiplication(List<_Token> tokens) {
    final out = <_Token>[];
    for (var i = 0; i < tokens.length; i++) {
      final t = tokens[i];
      if (out.isNotEmpty) {
        final prev = out.last;
        final prevEndsValue = prev.type == _TokType.number ||
            prev.type == _TokType.rparen ||
            (prev.type == _TokType.ident && !_isFunction(prev.text)) ||
            (prev.type == _TokType.op && (prev.text == '!' || prev.text == '%'));
        final curStartsValue = t.type == _TokType.number ||
            t.type == _TokType.lparen ||
            t.type == _TokType.ident;
        if (prevEndsValue && curStartsValue) {
          out.add(_Token(_TokType.op, '*'));
        }
      }
      out.add(t);
    }
    return out;
  }

  int _precedence(String op) {
    switch (op) {
      case '+':
      case '-':
        return 2;
      case '*':
      case '/':
        return 3;
      case 'u-': // unary minus
        return 4;
      case '^':
        return 5;
      case '!':
      case '%':
        return 6;
    }
    return 0;
  }

  bool _rightAssociative(String op) => op == '^' || op == 'u-';

  List<_Token> _toRpn(List<_Token> tokens) {
    final output = <_Token>[];
    final stack = <_Token>[];
    _Token? prev;
    for (final raw in tokens) {
      var t = raw;
      if (t.type == _TokType.op && t.text == '-') {
        final unary = prev == null ||
            prev.type == _TokType.op && prev.text != '!' && prev.text != '%' ||
            prev.type == _TokType.lparen ||
            prev.type == _TokType.comma;
        if (unary) t = _Token(_TokType.op, 'u-');
      }
      switch (t.type) {
        case _TokType.number:
          output.add(t);
          break;
        case _TokType.ident:
          if (_constants.containsKey(t.text)) {
            output.add(t);
          } else if (_isFunction(t.text)) {
            stack.add(t);
          } else {
            output.add(t); // variable
          }
          break;
        case _TokType.comma:
          while (stack.isNotEmpty && stack.last.type != _TokType.lparen) {
            output.add(stack.removeLast());
          }
          if (stack.isEmpty) throw ExpressionException('Misplaced comma');
          break;
        case _TokType.op:
          if (t.text == '!' || t.text == '%') {
            output.add(t); // postfix
          } else {
            while (stack.isNotEmpty &&
                stack.last.type == _TokType.op &&
                (_precedence(stack.last.text) > _precedence(t.text) ||
                    (_precedence(stack.last.text) == _precedence(t.text) &&
                        !_rightAssociative(t.text)))) {
              output.add(stack.removeLast());
            }
            stack.add(t);
          }
          break;
        case _TokType.lparen:
          stack.add(t);
          break;
        case _TokType.rparen:
          while (stack.isNotEmpty && stack.last.type != _TokType.lparen) {
            output.add(stack.removeLast());
          }
          if (stack.isEmpty) throw ExpressionException('Mismatched parentheses');
          stack.removeLast();
          if (stack.isNotEmpty &&
              stack.last.type == _TokType.ident &&
              _isFunction(stack.last.text)) {
            output.add(stack.removeLast());
          }
          break;
      }
      prev = t;
    }
    while (stack.isNotEmpty) {
      final top = stack.removeLast();
      if (top.type == _TokType.lparen || top.type == _TokType.rparen) {
        throw ExpressionException('Mismatched parentheses');
      }
      output.add(top);
    }
    return output;
  }

  double _evalRpn(List<_Token> rpn, Map<String, double> variables) {
    final stack = <double>[];
    for (final t in rpn) {
      switch (t.type) {
        case _TokType.number:
          stack.add(t.value);
          break;
        case _TokType.ident:
          if (_constants.containsKey(t.text)) {
            stack.add(_constants[t.text]!);
          } else if (_isFunction(t.text)) {
            _applyFunction(t.text, stack);
          } else if (variables.containsKey(t.text)) {
            stack.add(variables[t.text]!);
          } else {
            throw ExpressionException('Unknown symbol "${t.text}"');
          }
          break;
        case _TokType.op:
          _applyOperator(t.text, stack);
          break;
        default:
          throw ExpressionException('Unexpected token "${t.text}"');
      }
    }
    if (stack.length != 1) {
      throw ExpressionException('Invalid expression');
    }
    return stack.single;
  }

  void _applyOperator(String op, List<double> stack) {
    if (op == 'u-') {
      if (stack.isEmpty) throw ExpressionException('Invalid expression');
      stack.add(-stack.removeLast());
      return;
    }
    if (op == '!') {
      if (stack.isEmpty) throw ExpressionException('Invalid expression');
      stack.add(_factorial(stack.removeLast()));
      return;
    }
    if (op == '%') {
      if (stack.isEmpty) throw ExpressionException('Invalid expression');
      stack.add(stack.removeLast() / 100.0);
      return;
    }
    if (stack.length < 2) throw ExpressionException('Invalid expression');
    final b = stack.removeLast();
    final a = stack.removeLast();
    switch (op) {
      case '+':
        stack.add(a + b);
        break;
      case '-':
        stack.add(a - b);
        break;
      case '*':
        stack.add(a * b);
        break;
      case '/':
        if (b == 0) throw ExpressionException('Division by zero');
        stack.add(a / b);
        break;
      case '^':
        stack.add(math.pow(a, b).toDouble());
        break;
      default:
        throw ExpressionException('Unknown operator "$op"');
    }
  }

  void _applyFunction(String name, List<double> stack) {
    if (_variadic.contains(name)) {
      // These functions accept 1..n arguments already on the stack. Because we
      // do not track argument counts in RPN, variadic funcs use fixed arity:
      // log(x[,base]) is handled specially; the rest take 2 args.
      switch (name) {
        case 'log':
          // Ambiguous arity: treat as base-10 when a single value, but RPN
          // cannot distinguish; callers should use log10/log2 or root/gcd/min/max
          // with explicit args. We support log with 1 arg here.
          if (stack.isEmpty) throw ExpressionException('log needs an argument');
          stack.add(_log10(stack.removeLast()));
          return;
        case 'root':
          final n = stack.removeLast();
          final x = stack.removeLast();
          stack.add(_nthRoot(x, n));
          return;
        case 'max':
          final b = stack.removeLast();
          final a = stack.removeLast();
          stack.add(math.max(a, b));
          return;
        case 'min':
          final b = stack.removeLast();
          final a = stack.removeLast();
          stack.add(math.min(a, b));
          return;
        case 'gcd':
          final b = stack.removeLast();
          final a = stack.removeLast();
          stack.add(_gcd(a, b));
          return;
      }
    }
    if (stack.isEmpty) throw ExpressionException('$name needs an argument');
    final x = stack.removeLast();
    stack.add(_unaryFunction(name, x));
  }

  double _unaryFunction(String name, double x) {
    switch (name) {
      case 'sin':
        return math.sin(angleMode.toRadians(x));
      case 'cos':
        return math.cos(angleMode.toRadians(x));
      case 'tan':
        return math.tan(angleMode.toRadians(x));
      case 'asin':
        return angleMode.fromRadians(math.asin(x));
      case 'acos':
        return angleMode.fromRadians(math.acos(x));
      case 'atan':
        return angleMode.fromRadians(math.atan(x));
      case 'sinh':
        return (math.exp(x) - math.exp(-x)) / 2;
      case 'cosh':
        return (math.exp(x) + math.exp(-x)) / 2;
      case 'tanh':
        final ex = math.exp(x);
        final enx = math.exp(-x);
        return (ex - enx) / (ex + enx);
      case 'ln':
        return math.log(x);
      case 'log10':
        return _log10(x);
      case 'log2':
        return math.log(x) / math.ln2;
      case 'sqrt':
        if (x < 0) throw ExpressionException('sqrt of negative number');
        return math.sqrt(x);
      case 'cbrt':
        return x < 0 ? -math.pow(-x, 1 / 3).toDouble() : math.pow(x, 1 / 3).toDouble();
      case 'exp':
        return math.exp(x);
      case 'abs':
        return x.abs();
      case 'sign':
        return x.sign;
      case 'round':
        return x.roundToDouble();
      case 'floor':
        return x.floorToDouble();
      case 'ceil':
        return x.ceilToDouble();
      case 'fact':
        return _factorial(x);
      case 'inv':
        if (x == 0) throw ExpressionException('Division by zero');
        return 1 / x;
      case 'deg':
        return x * 180 / math.pi;
      case 'rad':
        return x * math.pi / 180;
    }
    throw ExpressionException('Unknown function "$name"');
  }

  double _log10(double x) => math.log(x) / math.ln10;

  double _nthRoot(double x, double n) {
    if (n == 0) throw ExpressionException('0th root is undefined');
    if (x < 0 && n.round() % 2 != 0) {
      return -math.pow(-x, 1 / n).toDouble();
    }
    return math.pow(x, 1 / n).toDouble();
  }

  double _gcd(double a, double b) {
    var x = a.abs().round();
    var y = b.abs().round();
    while (y != 0) {
      final t = y;
      y = x % y;
      x = t;
    }
    return x.toDouble();
  }

  double _factorial(double x) {
    if (x < 0 || x != x.roundToDouble()) {
      throw ExpressionException('Factorial needs a non-negative integer');
    }
    if (x > 170) throw ExpressionException('Factorial too large');
    var result = 1.0;
    for (var i = 2; i <= x.round(); i++) {
      result *= i;
    }
    return result;
  }
}

/// Formats a numeric result for display, trimming trailing zeros and using
/// scientific notation for very large or very small magnitudes.
String formatNumber(double v, {int precision = 12}) {
  if (v.isNaN) return 'Error';
  if (v.isInfinite) return v.isNegative ? '-∞' : '∞';
  if (v == 0) return '0';
  final abs = v.abs();
  if (abs >= 1e15 || abs < 1e-9) {
    var s = v.toStringAsExponential(6);
    s = s.replaceAllMapped(RegExp(r'\.?0+e'), (m) => 'e');
    return s;
  }
  if (v == v.roundToDouble() && abs < 1e15) {
    return v.toInt().toString();
  }
  var s = v.toStringAsPrecision(precision);
  if (s.contains('.') && !s.contains('e')) {
    s = s.replaceFirst(RegExp(r'0+$'), '');
    s = s.replaceFirst(RegExp(r'\.$'), '');
  }
  return s;
}
