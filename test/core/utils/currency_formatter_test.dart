import 'package:flutter_test/flutter_test.dart';
import 'package:numix/core/utils/currency_formatter.dart';

void main() {
  setUp(() {
    CurrencyFormatter.clearCache();
  });

  group('CurrencyFormatter', () {
    test(
      'formats es_CO with prefix symbol, ASCII space, dot thousands, comma decimals',
      () {
        expect(CurrencyFormatter.format(12500.5, symbol: r'$'), r'$ 12.500,50');
        expect(CurrencyFormatter.format(50000, symbol: 'COP'), 'COP 50.000,00');
        expect(
          CurrencyFormatter.format(50000, symbol: 'COP', decimalDigits: 0),
          'COP 50.000',
        );
        expect(CurrencyFormatter.format(100, symbol: '€'), '€ 100,00');
        expect(CurrencyFormatter.format(-0.0, symbol: r'$'), r'$ 0,00');
      },
    );

    test('supports explicit non-es_CO locale using intl pattern', () {
      final us = CurrencyFormatter.format(
        12500.5,
        symbol: r'$',
        locale: 'en_US',
      );
      expect(us, r'$12,500.50');
    });

    test('caches NumberFormat instances without string-key collisions', () {
      final f1 = CurrencyFormatter.getFormatter(
        symbol: 'COP',
        decimalDigits: 0,
      );
      final f2 = CurrencyFormatter.getFormatter(
        symbol: 'COP',
        decimalDigits: 0,
      );
      expect(identical(f1, f2), isTrue);

      final c1 = CurrencyFormatter.getFormatter(
        locale: 'es',
        symbol: 'MX-1',
        decimalDigits: 2,
      );
      final c2 = CurrencyFormatter.getFormatter(
        locale: 'es-MX',
        symbol: '1',
        decimalDigits: 2,
      );
      expect(identical(c1, c2), isFalse);
    });

    test('handles NaN, infinities, and invalid decimalDigits', () {
      expect(CurrencyFormatter.format(double.nan, symbol: r'$'), r'$--');
      expect(CurrencyFormatter.format(double.infinity, symbol: 'COP'), 'COP--');
      expect(
        CurrencyFormatter.format(double.negativeInfinity, symbol: '€'),
        '€--',
      );
      expect(
        () => CurrencyFormatter.getFormatter(symbol: r'$', decimalDigits: -1),
        throwsArgumentError,
      );
    });

    test('enforces bounded cache size', () {
      for (var i = 0; i < CurrencyFormatter.maxCacheEntries + 10; i++) {
        CurrencyFormatter.getFormatter(symbol: 'S$i', decimalDigits: 2);
      }
      expect(CurrencyFormatter.cacheLength, CurrencyFormatter.maxCacheEntries);
    });
  });
}
