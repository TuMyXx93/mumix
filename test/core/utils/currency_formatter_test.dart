import 'package:flutter_test/flutter_test.dart';
import 'package:numix/core/utils/currency_formatter.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formats currency with default symbol and decimals', () {
      final formatted = CurrencyFormatter.format(12500.5, symbol: r'$');
      expect(formatted, contains(r'$'));
      expect(formatted, contains('12'));
    });

    test('caches NumberFormat instances for low-end device optimization', () {
      final formatter1 = CurrencyFormatter.getFormatter(symbol: 'COP', decimalDigits: 0);
      final formatter2 = CurrencyFormatter.getFormatter(symbol: 'COP', decimalDigits: 0);

      expect(identical(formatter1, formatter2), isTrue);
    });

    test('supports custom symbols like COP, EUR, USD', () {
      final cop = CurrencyFormatter.format(50000, symbol: 'COP');
      final eur = CurrencyFormatter.format(100, symbol: '€');

      expect(cop, contains('COP'));
      expect(eur, contains('€'));
    });
  });
}
