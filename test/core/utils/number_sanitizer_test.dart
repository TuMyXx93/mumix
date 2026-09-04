import 'package:flutter_test/flutter_test.dart';
import 'package:numix/core/utils/number_sanitizer.dart';

void main() {
  group('NumberSanitizer.tryParse', () {
    test('parses dot decimal correctly', () {
      expect(NumberSanitizer.tryParse('123.45'), 123.45);
    });

    test('parses comma decimal correctly', () {
      expect(NumberSanitizer.tryParse('123,45'), 123.45);
      expect(NumberSanitizer.tryParse('0,99'), 0.99);
    });

    test('handles leading and trailing whitespace', () {
      expect(NumberSanitizer.tryParse('  500,25  '), 500.25);
    });

    test('returns null for empty or null inputs', () {
      expect(NumberSanitizer.tryParse(''), isNull);
      expect(NumberSanitizer.tryParse('   '), isNull);
      expect(NumberSanitizer.tryParse(null), isNull);
    });

    test('returns null for non-numeric inputs', () {
      expect(NumberSanitizer.tryParse('abc'), isNull);
      expect(NumberSanitizer.tryParse('12.34.56'), isNull);
      expect(NumberSanitizer.tryParse('12,34,56'), isNull);
    });
  });

  group('NumberSanitizer.roundCommercial', () {
    test('eliminates floating point arithmetic drift', () {
      // 0.1 + 0.2 in standard IEEE 754 is 0.30000000000000004
      final driftValue = 0.1 + 0.2;
      expect(NumberSanitizer.roundCommercial(driftValue, decimals: 2), 0.3);
    });

    test('rounds correctly with different decimal counts', () {
      expect(NumberSanitizer.roundCommercial(123.456, decimals: 2), 123.46);
      expect(NumberSanitizer.roundCommercial(123.454, decimals: 2), 123.45);
      expect(NumberSanitizer.roundCommercial(123.4, decimals: 0), 123.0);
      expect(NumberSanitizer.roundCommercial(123.6, decimals: 0), 124.0);
    });
  });
}
