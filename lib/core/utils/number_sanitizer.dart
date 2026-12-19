import 'exact_decimal.dart';

/// Centralized number parsing, separator normalization, commercial limit
/// enforcement, and exact half-up rounding utility.
class NumberSanitizer {
  static const double maxCommercialValue = 999999999999.99;

  static final ExactDecimal _maxCommercialExact = ExactDecimal.maxCommercial;

  static final RegExp _leadingCurrencyPattern = RegExp(
    r'^(?:US\$|R\$|S\/|\$|€|£|¥|₡|₱|₹|(?:COP|USD|EUR|MXN|ARS|CLP|PEN|BRL|GBP)(?=\s|\d|[+-]|[.,]))',
    caseSensitive: false,
  );

  static final RegExp _trailingCurrencyPattern = RegExp(
    r'(?:US\$|R\$|S\/|\$|€|£|¥|₡|₱|₹|(?<=\s|\d)(?:COP|USD|EUR|MXN|ARS|CLP|PEN|BRL|GBP))$',
    caseSensitive: false,
  );

  static final RegExp _scientificPattern = RegExp(
    r'^(?:\d+(?:\.\d+)?|\.\d+)[eE][+-]?\d+$',
  );

  static final RegExp _digitsAndSeparatorsPattern = RegExp(r'^[\d.,]+$');
  static final RegExp _dotThousandsPattern = RegExp(
    r'^[1-9]\d{0,2}(?:\.\d{3})+$',
  );
  static final RegExp _commaThousandsPattern = RegExp(
    r'^[1-9]\d{0,2}(?:,\d{3})+$',
  );
  static final RegExp _shortThousandsIntPattern = RegExp(r'^[1-9]\d{0,2}$');

  /// Normalizes a localized numeric string (COP/LatAm thousands with `.`,
  /// US thousands with `,`, currency prefix/suffix, spaces) into a canonical
  /// decimal string suitable for [ExactDecimal.tryParseCanonical].
  ///
  /// Returns `null` for empty, ambiguous, malformed, or non-finite inputs.
  static String? normalizeNumberString(String? input) {
    if (input == null) return null;
    var working = input
        .replaceAll('\u00A0', ' ')
        .replaceAll('\u202F', ' ')
        .trim();
    if (working.isEmpty) return null;

    var hasSign = false;
    var isNegative = false;

    if (working.startsWith('+') || working.startsWith('-')) {
      hasSign = true;
      isNegative = working.startsWith('-');
      working = working.substring(1).trim();
    }

    final leadingCurrency = _leadingCurrencyPattern.firstMatch(working);
    if (leadingCurrency != null) {
      working = working.substring(leadingCurrency.end).trim();
    }

    if (working.startsWith('+') || working.startsWith('-')) {
      if (hasSign) return null;
      hasSign = true;
      isNegative = working.startsWith('-');
      working = working.substring(1).trim();
    }

    final trailingCurrency = _trailingCurrencyPattern.firstMatch(working);
    if (trailingCurrency != null) {
      working = working.substring(0, trailingCurrency.start).trim();
    }

    if (working.isEmpty || working.contains(RegExp(r'\s'))) {
      return null;
    }

    final signPrefix = isNegative ? '-' : '';

    if (_scientificPattern.hasMatch(working)) {
      return '$signPrefix$working';
    }

    if (!_digitsAndSeparatorsPattern.hasMatch(working) ||
        !working.contains(RegExp(r'\d'))) {
      return null;
    }

    final dotCount = '.'.allMatches(working).length;
    final commaCount = ','.allMatches(working).length;

    if (dotCount > 0 && commaCount > 0) {
      final lastDot = working.lastIndexOf('.');
      final lastComma = working.lastIndexOf(',');
      final decimalSep = lastDot > lastComma ? '.' : ',';
      final groupSep = decimalSep == '.' ? ',' : '.';
      final lastSepIndex = lastDot > lastComma ? lastDot : lastComma;

      final intPart = working.substring(0, lastSepIndex);
      final fracPart = working.substring(lastSepIndex + 1);

      if (fracPart.isEmpty ||
          fracPart.contains('.') ||
          fracPart.contains(',')) {
        return null;
      }

      if (intPart.contains(decimalSep)) {
        return null;
      }

      if (intPart.contains(groupSep)) {
        final groupPattern = groupSep == '.'
            ? _dotThousandsPattern
            : _commaThousandsPattern;
        if (!groupPattern.hasMatch(intPart)) {
          return null;
        }
      } else if (intPart.isEmpty) {
        return null;
      }

      final cleanInt = intPart.replaceAll(groupSep, '');
      return '$signPrefix$cleanInt.$fracPart';
    }

    if (dotCount > 1) {
      if (!_dotThousandsPattern.hasMatch(working)) return null;
      return '$signPrefix${working.replaceAll('.', '')}';
    }

    if (commaCount > 1) {
      if (!_commaThousandsPattern.hasMatch(working)) return null;
      return '$signPrefix${working.replaceAll(',', '')}';
    }

    if (dotCount == 1) {
      final parts = working.split('.');
      final intPart = parts[0];
      final fracPart = parts[1];
      if (fracPart.isEmpty) return null;
      if (_shortThousandsIntPattern.hasMatch(intPart) && fracPart.length == 3) {
        return '$signPrefix$intPart$fracPart';
      }
      final cleanInt = intPart.isEmpty ? '0' : intPart;
      return '$signPrefix$cleanInt.$fracPart';
    }

    if (commaCount == 1) {
      final parts = working.split(',');
      final intPart = parts[0];
      final fracPart = parts[1];
      if (fracPart.isEmpty) return null;
      if (_shortThousandsIntPattern.hasMatch(intPart) && fracPart.length == 3) {
        return '$signPrefix$intPart$fracPart';
      }
      final cleanInt = intPart.isEmpty ? '0' : intPart;
      return '$signPrefix$cleanInt.$fracPart';
    }

    return '$signPrefix$working';
  }

  /// Checks whether [value] lies within `[-maxCommercialValue, maxCommercialValue]`.
  static bool isWithinCommercialLimit(ExactDecimal value) {
    return value.abs().compareTo(_maxCommercialExact) <= 0;
  }

  /// Parses [input] into an [ExactDecimal].
  /// Returns `null` for invalid, non-finite, or (when enabled) out-of-range inputs.
  static ExactDecimal? tryParseExact(
    String? input, {
    bool enforceCommercialLimit = false,
  }) {
    final normalized = normalizeNumberString(input);
    if (normalized == null) return null;
    final parsed = ExactDecimal.tryParseCanonical(normalized);
    if (parsed == null) return null;
    if (enforceCommercialLimit && !isWithinCommercialLimit(parsed)) {
      return null;
    }
    return parsed;
  }

  /// Parses [input] tolerating COP/LatAm and US separators as well as currency
  /// symbols. Returns `null` if invalid, non-finite, or outside the commercial
  /// limit (when [enforceCommercialLimit] is `true`).
  static double? tryParse(String? input, {bool enforceCommercialLimit = true}) {
    final exact = tryParseExact(
      input,
      enforceCommercialLimit: enforceCommercialLimit,
    );
    if (exact == null) return null;
    final value = exact.toDouble();
    if (!value.isFinite) return null;
    return value == 0.0 ? 0.0 : value;
  }

  /// Performs exact commercial half-up rounding to [decimals] places (`>= 0`)
  /// using [ExactDecimal] to avoid binary floating-point drift (e.g. `1.005`
  /// rounds to `1.01`, not `1.00`).
  static double roundCommercial(double value, {int decimals = 2}) {
    if (decimals < 0) {
      throw ArgumentError.value(decimals, 'decimals', 'Decimals must be >= 0');
    }
    if (!value.isFinite) return value;
    final exact = ExactDecimal.fromDouble(value);
    if (exact == null) return value;
    final rounded = exact.roundHalfUp(decimals).toDouble();
    return rounded == 0.0 ? 0.0 : rounded;
  }
}
