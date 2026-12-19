/// Immutable arbitrary-precision base-10 decimal backed by [BigInt].
///
/// Designed for commercial arithmetic (pricing, discounts, margins, taxes)
/// without binary IEEE-754 floating-point drift (e.g. `1.005`, `0.1 + 0.2`,
/// `1 - 0.9999`).
class ExactDecimal implements Comparable<ExactDecimal> {
  ExactDecimal._(this.unscaled, this.scale);

  factory ExactDecimal(BigInt unscaled, int scale) {
    if (scale < 0) {
      throw ArgumentError.value(scale, 'scale', 'Scale must be >= 0');
    }
    if (unscaled == BigInt.zero) {
      return ExactDecimal._(BigInt.zero, 0);
    }
    return ExactDecimal._(unscaled, scale);
  }

  final BigInt unscaled;
  final int scale;

  static final ExactDecimal zero = ExactDecimal._(BigInt.zero, 0);
  static final ExactDecimal one = ExactDecimal._(BigInt.one, 0);
  static final ExactDecimal hundred = ExactDecimal._(BigInt.from(100), 0);
  static final ExactDecimal maxCommercial = ExactDecimal._(
    BigInt.parse('99999999999999'),
    2,
  );

  static const int _maxExponent = 400;

  static final RegExp _canonicalPattern = RegExp(
    r'^([+-]?)(?:(\d+)(?:\.(\d*))?|\.(\d+))(?:[eE]([+-]?\d+))?$',
  );

  static final List<double> _pow10Double = List<double>.generate(
    23,
    (exp) => _computePow10Double(exp),
    growable: false,
  );

  static double _computePow10Double(int exp) {
    var result = 1.0;
    for (var i = 0; i < exp; i++) {
      result *= 10.0;
    }
    return result;
  }

  static BigInt _pow10BigInt(int exp) => BigInt.from(10).pow(exp);

  /// Parses a canonical decimal string (optional sign, dot decimal, optional
  /// scientific exponent within `[-400, 400]`).
  static ExactDecimal? tryParseCanonical(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;

    final match = _canonicalPattern.firstMatch(trimmed);
    if (match == null) return null;

    final sign = match.group(1);
    final intPart = match.group(2) ?? '';
    final fracPart = match.group(3) ?? match.group(4) ?? '';
    final expPart = match.group(5);

    var exp = 0;
    if (expPart != null) {
      final parsedExp = int.tryParse(expPart);
      if (parsedExp == null || parsedExp.abs() > _maxExponent) {
        return null;
      }
      exp = parsedExp;
    }

    final digits = '$intPart$fracPart';
    if (digits.isEmpty) return null;

    final parsedDigits = BigInt.tryParse(digits);
    if (parsedDigits == null) return null;

    if (parsedDigits == BigInt.zero) {
      return ExactDecimal.zero;
    }

    final rawScale = fracPart.length - exp;
    BigInt scaledValue;
    int finalScale;
    if (rawScale < 0) {
      final shift = -rawScale;
      if (shift > _maxExponent) return null;
      scaledValue = parsedDigits * _pow10BigInt(shift);
      finalScale = 0;
    } else {
      if (rawScale > _maxExponent + fracPart.length) return null;
      scaledValue = parsedDigits;
      finalScale = rawScale;
    }

    if (sign == '-') {
      scaledValue = -scaledValue;
    }
    return ExactDecimal(scaledValue, finalScale);
  }

  /// Converts a finite [double] using Dart's shortest round-trip string form.
  /// Returns `null` for `NaN` or infinities.
  static ExactDecimal? fromDouble(double value) {
    if (!value.isFinite) return null;
    if (value == 0.0) return ExactDecimal.zero;
    return tryParseCanonical(value.toString());
  }

  bool get isZero => unscaled == BigInt.zero;
  bool get isNegative => unscaled.isNegative;

  ExactDecimal operator -() {
    if (isZero) return ExactDecimal.zero;
    return ExactDecimal._(-unscaled, scale);
  }

  ExactDecimal abs() {
    if (!isNegative) return this;
    return ExactDecimal._(-unscaled, scale);
  }

  ExactDecimal operator +(ExactDecimal other) {
    if (isZero) return other;
    if (other.isZero) return this;
    if (scale == other.scale) {
      return ExactDecimal(unscaled + other.unscaled, scale);
    }
    if (scale > other.scale) {
      final factor = _pow10BigInt(scale - other.scale);
      return ExactDecimal(unscaled + other.unscaled * factor, scale);
    }
    final factor = _pow10BigInt(other.scale - scale);
    return ExactDecimal(unscaled * factor + other.unscaled, other.scale);
  }

  ExactDecimal operator -(ExactDecimal other) {
    if (other.isZero) return this;
    return this + (-other);
  }

  ExactDecimal operator *(ExactDecimal other) {
    if (isZero || other.isZero) return ExactDecimal.zero;
    return ExactDecimal(unscaled * other.unscaled, scale + other.scale);
  }

  ExactDecimal divideByPowerOfTen(int exponent) {
    if (exponent < 0) {
      throw ArgumentError.value(exponent, 'exponent', 'Exponent must be >= 0');
    }
    if (isZero || exponent == 0) return this;
    return ExactDecimal._(unscaled, scale + exponent);
  }

  /// Rounds using commercial half-up semantics (ties away from zero).
  ExactDecimal roundHalfUp(int decimals) {
    if (decimals < 0) {
      throw ArgumentError.value(decimals, 'decimals', 'Decimals must be >= 0');
    }
    if (isZero) {
      return decimals == 0
          ? ExactDecimal.zero
          : ExactDecimal._(BigInt.zero, decimals);
    }
    if (decimals >= scale) {
      if (decimals == scale) return this;
      return ExactDecimal._(
        unscaled * _pow10BigInt(decimals - scale),
        decimals,
      );
    }

    final diff = scale - decimals;
    final divisor = _pow10BigInt(diff);
    final absVal = unscaled.abs();
    var quotient = absVal ~/ divisor;
    final remainder = absVal % divisor;

    if (remainder * BigInt.two >= divisor) {
      quotient += BigInt.one;
    }
    if (quotient == BigInt.zero) {
      return ExactDecimal._(BigInt.zero, decimals);
    }
    if (isNegative) {
      quotient = -quotient;
    }
    return ExactDecimal._(quotient, decimals);
  }

  /// Divides `this` by [other] and rounds half-up to [decimals] places.
  ExactDecimal divideAndRound(ExactDecimal other, {required int decimals}) {
    if (decimals < 0) {
      throw ArgumentError.value(decimals, 'decimals', 'Decimals must be >= 0');
    }
    if (other.isZero) {
      throw ArgumentError.value(other, 'other', 'Cannot divide by zero');
    }
    if (isZero) {
      return decimals == 0
          ? ExactDecimal.zero
          : ExactDecimal._(BigInt.zero, decimals);
    }

    final resultNegative = isNegative != other.isNegative;
    final numerator = unscaled.abs() * _pow10BigInt(other.scale + decimals);
    final denominator = other.unscaled.abs() * _pow10BigInt(scale);

    var quotient = numerator ~/ denominator;
    final remainder = numerator % denominator;

    if (remainder * BigInt.two >= denominator) {
      quotient += BigInt.one;
    }
    if (quotient == BigInt.zero) {
      return ExactDecimal._(BigInt.zero, decimals);
    }
    if (resultNegative) {
      quotient = -quotient;
    }
    return ExactDecimal._(quotient, decimals);
  }

  /// Converts to IEEE-754 [double] without invoking `double.parse`.
  double toDouble() {
    if (isZero) return 0.0;
    if (scale == 0) return unscaled.toDouble();

    var value = unscaled.toDouble();
    var remaining = scale;
    if (!value.isFinite) {
      var trimmed = unscaled;
      while (remaining > 0 && !trimmed.toDouble().isFinite) {
        final step = remaining > 22 ? 22 : remaining;
        trimmed = trimmed ~/ _pow10BigInt(step);
        remaining -= step;
      }
      value = trimmed.toDouble();
    }

    while (remaining > 0) {
      final step = remaining > 22 ? 22 : remaining;
      value /= _pow10Double[step];
      remaining -= step;
    }
    return value;
  }

  /// Formats as a plain canonical decimal string without scientific notation.
  String toCanonicalString({bool stripTrailingZeros = true}) {
    if (isZero) {
      if (stripTrailingZeros || scale == 0) return '0';
      return '0.${'0' * scale}';
    }

    final sign = isNegative ? '-' : '';
    final digits = unscaled.abs().toString();
    if (scale == 0) return '$sign$digits';

    String intPart;
    String fracPart;
    if (digits.length <= scale) {
      intPart = '0';
      fracPart = digits.padLeft(scale, '0');
    } else {
      final split = digits.length - scale;
      intPart = digits.substring(0, split);
      fracPart = digits.substring(split);
    }

    if (stripTrailingZeros) {
      fracPart = fracPart.replaceFirst(RegExp(r'0+$'), '');
      if (fracPart.isEmpty) {
        return '$sign$intPart';
      }
    }
    return '$sign$intPart.$fracPart';
  }

  (BigInt, int) _canonicalPair() {
    if (isZero) return (BigInt.zero, 0);
    var u = unscaled;
    var s = scale;
    final ten = BigInt.from(10);
    while (s > 0 && u % ten == BigInt.zero) {
      u = u ~/ ten;
      s -= 1;
    }
    return (u, s);
  }

  @override
  int compareTo(ExactDecimal other) {
    if (isZero && other.isZero) return 0;
    if (scale == other.scale) {
      return unscaled.compareTo(other.unscaled);
    }
    if (scale > other.scale) {
      final factor = _pow10BigInt(scale - other.scale);
      return unscaled.compareTo(other.unscaled * factor);
    }
    final factor = _pow10BigInt(other.scale - scale);
    return (unscaled * factor).compareTo(other.unscaled);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ExactDecimal) return false;
    return _canonicalPair() == other._canonicalPair();
  }

  @override
  int get hashCode {
    final pair = _canonicalPair();
    return Object.hash(pair.$1, pair.$2);
  }

  @override
  String toString() => toCanonicalString();
}
