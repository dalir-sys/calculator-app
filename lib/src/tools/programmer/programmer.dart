// Pure integer / bitwise helpers for the programmer calculator. Uses BigInt
// so results are correct on the web (where `int` is a 53-bit JS double).

enum NumBase { bin, oct, dec, hex }

extension NumBaseInfo on NumBase {
  int get radix {
    switch (this) {
      case NumBase.bin:
        return 2;
      case NumBase.oct:
        return 8;
      case NumBase.dec:
        return 10;
      case NumBase.hex:
        return 16;
    }
  }

  String get label {
    switch (this) {
      case NumBase.bin:
        return 'BIN';
      case NumBase.oct:
        return 'OCT';
      case NumBase.dec:
        return 'DEC';
      case NumBase.hex:
        return 'HEX';
    }
  }
}

/// Parses [text] in [base]; returns null if it is not a valid value.
BigInt? parseInBase(String text, NumBase base) {
  final t = text.trim().toLowerCase().replaceAll(' ', '');
  if (t.isEmpty) return BigInt.zero;
  var negative = false;
  var body = t;
  if (body.startsWith('-')) {
    negative = true;
    body = body.substring(1);
  }
  if (body.isEmpty) return null;
  final value = BigInt.tryParse(body, radix: base.radix);
  if (value == null) return null;
  return negative ? -value : value;
}

/// Formats [value] in [base] (uppercase for hex).
String formatInBase(BigInt value, NumBase base) {
  if (base == NumBase.hex) return value.toRadixString(16).toUpperCase();
  return value.toRadixString(base.radix);
}

/// Bit width used for the unary NOT operation (and unsigned display).
const int kDefaultBitWidth = 64;

BigInt _mask(int width) => (BigInt.one << width) - BigInt.one;

BigInt bitwiseAnd(BigInt a, BigInt b) => a & b;
BigInt bitwiseOr(BigInt a, BigInt b) => a | b;
BigInt bitwiseXor(BigInt a, BigInt b) => a ^ b;
BigInt shiftLeft(BigInt a, int by) => a << by;
BigInt shiftRight(BigInt a, int by) => a >> by;

/// Bitwise NOT within [width] bits (two's-complement style).
BigInt bitwiseNot(BigInt a, {int width = kDefaultBitWidth}) => (~a) & _mask(width);

/// Population count (number of set bits) of the absolute value.
int popCount(BigInt a) {
  var v = a.abs();
  var count = 0;
  while (v > BigInt.zero) {
    if (v.isOdd) count++;
    v = v >> 1;
  }
  return count;
}
