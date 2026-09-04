import 'package:intl/intl.dart';

/// Lightweight, high-performance currency formatter with memory caching.
/// Optimized for low-end mobile devices to avoid instantiating [NumberFormat]
/// repeatedly during high-frequency build frames.
class CurrencyFormatter {
  static final Map<String, NumberFormat> _cache = <String, NumberFormat>{};

  /// Retrieves or lazily creates a cached [NumberFormat] instance.
  static NumberFormat getFormatter({
    required String symbol,
    int decimalDigits = 2,
    String? locale,
  }) {
    final key = '$locale-$symbol-$decimalDigits';
    return _cache.putIfAbsent(
      key,
      () => NumberFormat.currency(
        symbol: symbol,
        decimalDigits: decimalDigits,
        locale: locale,
      ),
    );
  }

  /// Formats a numeric [value] using the cached formatter.
  static String format(
    double value, {
    required String symbol,
    int decimalDigits = 2,
    String? locale,
  }) {
    if (value.isNaN || value.isInfinite) {
      return '$symbol--';
    }
    return getFormatter(
      symbol: symbol,
      decimalDigits: decimalDigits,
      locale: locale,
    ).format(value);
  }
}
