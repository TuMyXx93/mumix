import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

typedef _FormatterKey = ({String locale, String symbol, int decimalDigits});

/// Lightweight, high-performance currency formatter with bounded memory caching.
///
/// Defaults to Colombian Spanish (`es_CO`) using prefix symbol + ASCII space,
/// dot thousands separators, and comma decimal separators (e.g. `$ 12.500,50`,
/// `COP 50.000`). Explicit non-`es_CO` locales use `intl`'s native pattern.
class CurrencyFormatter {
  static const String defaultLocale = 'es_CO';
  static const int maxCacheEntries = 32;

  static final Map<_FormatterKey, NumberFormat> _cache =
      <_FormatterKey, NumberFormat>{};

  /// Retrieves or lazily creates a cached [NumberFormat] instance.
  static NumberFormat getFormatter({
    required String symbol,
    int decimalDigits = 2,
    String? locale,
  }) {
    if (decimalDigits < 0) {
      throw ArgumentError.value(
        decimalDigits,
        'decimalDigits',
        'decimalDigits must be >= 0',
      );
    }

    final effectiveLocale = locale ?? defaultLocale;
    final key = (
      locale: effectiveLocale,
      symbol: symbol,
      decimalDigits: decimalDigits,
    );

    final cached = _cache[key];
    if (cached != null) return cached;

    if (_cache.length >= maxCacheEntries) {
      _cache.remove(_cache.keys.first);
    }

    final normalizedLocale = effectiveLocale.toLowerCase();
    final isColombianSpanish =
        normalizedLocale == 'es_co' || normalizedLocale == 'es-co';

    final formatter = isColombianSpanish
        ? NumberFormat.currency(
            locale: defaultLocale,
            symbol: symbol,
            decimalDigits: decimalDigits,
            customPattern: decimalDigits > 0
                ? '\u00A4 #,##0.${'0' * decimalDigits}'
                : '\u00A4 #,##0',
          )
        : NumberFormat.currency(
            locale: effectiveLocale,
            symbol: symbol,
            decimalDigits: decimalDigits,
          );

    _cache[key] = formatter;
    return formatter;
  }

  /// Formats a numeric [value] using the cached formatter.
  /// Returns `'$symbol--'` for non-finite values (`NaN`, `Infinity`).
  static String format(
    double value, {
    required String symbol,
    int decimalDigits = 2,
    String? locale,
  }) {
    if (!value.isFinite) {
      return '$symbol--';
    }
    final safeValue = value == 0.0 ? 0.0 : value;
    return getFormatter(
      symbol: symbol,
      decimalDigits: decimalDigits,
      locale: locale,
    ).format(safeValue);
  }

  @visibleForTesting
  static int get cacheLength => _cache.length;

  @visibleForTesting
  static void clearCache() => _cache.clear();
}
