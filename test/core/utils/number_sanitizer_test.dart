import 'package:flutter_test/flutter_test.dart';
import 'package:numix/core/utils/exact_decimal.dart';
import 'package:numix/core/utils/number_sanitizer.dart';

void main() {
  group('ExactDecimal', () {
    test('handles arithmetic, equality, comparison and canonical strings', () {
      final a = ExactDecimal.tryParseCanonical('0.1')!;
      final b = ExactDecimal.tryParseCanonical('0.2')!;
      final c = ExactDecimal.tryParseCanonical('0.300')!;

      expect(a + b, equals(c));
      expect((a + b).hashCode, equals(c.hashCode));
      expect((a + b).toCanonicalString(), '0.3');
      expect((a + b).toCanonicalString(stripTrailingZeros: false), '0.3');
      expect((c - c).toCanonicalString(stripTrailingZeros: false), '0');
      expect((-ExactDecimal.zero).isZero, isTrue);
      expect((-a).abs(), equals(a));
      expect(a.compareTo(b), lessThan(0));
      expect(b.compareTo(a), greaterThan(0));
      expect(c.compareTo(a + b), 0);
      expect((a * b).toCanonicalString(), '0.02');
      expect(
        ExactDecimal.one.divideByPowerOfTen(2).toCanonicalString(),
        '0.01',
      );
      expect(
        ExactDecimal.zero
            .roundHalfUp(2)
            .toCanonicalString(stripTrailingZeros: false),
        '0.00',
      );
      expect(
        ExactDecimal.tryParseCanonical(
          '1.5',
        )!.roundHalfUp(3).toCanonicalString(stripTrailingZeros: false),
        '1.500',
      );
      expect(
        ExactDecimal.tryParseCanonical(
          '-1.005',
        )!.roundHalfUp(2).toCanonicalString(),
        '-1.01',
      );
      expect(
        ExactDecimal.tryParseCanonical('-0.004')!.roundHalfUp(2).isZero,
        isTrue,
      );
      expect(
        ExactDecimal.zero.divideAndRound(ExactDecimal.one, decimals: 2).isZero,
        isTrue,
      );
      expect(
        ExactDecimal.tryParseCanonical('-10')!
            .divideAndRound(ExactDecimal.tryParseCanonical('4')!, decimals: 2)
            .toCanonicalString(),
        '-2.5',
      );
      expect(
        ExactDecimal.tryParseCanonical('10')!
            .divideAndRound(ExactDecimal.tryParseCanonical('3')!, decimals: 2)
            .toCanonicalString(),
        '3.33',
      );
      expect(
        ExactDecimal.tryParseCanonical('1e-30')!.toDouble(),
        closeTo(1e-30, 1e-44),
      );
      expect(
        ExactDecimal.tryParseCanonical(
          '1e350',
        )!.divideByPowerOfTen(350).toDouble(),
        closeTo(1.0, 1e-12),
      );
      expect(
        (ExactDecimal.tryParseCanonical('0.1')! +
                ExactDecimal.tryParseCanonical('0.05')!)
            .toCanonicalString(),
        '0.15',
      );
      expect(
        ExactDecimal.tryParseCanonical(
          '1.23',
        )!.roundHalfUp(2).toCanonicalString(stripTrailingZeros: false),
        '1.23',
      );
      expect(
        ExactDecimal.zero.divideAndRound(ExactDecimal.one, decimals: 0).isZero,
        isTrue,
      );
      expect(
        ExactDecimal.tryParseCanonical('0.001')!
            .divideAndRound(ExactDecimal.tryParseCanonical('10')!, decimals: 2)
            .isZero,
        isTrue,
      );
      expect(ExactDecimal.tryParseCanonical('12.5')!.toString(), '12.5');
    });

    test('validates illegal arguments and rejects extreme exponents', () {
      expect(() => ExactDecimal(BigInt.one, -1), throwsArgumentError);
      expect(
        () => ExactDecimal.one.divideByPowerOfTen(-1),
        throwsArgumentError,
      );
      expect(() => ExactDecimal.one.roundHalfUp(-1), throwsArgumentError);
      expect(
        () => ExactDecimal.one.divideAndRound(ExactDecimal.one, decimals: -1),
        throwsArgumentError,
      );
      expect(
        () => ExactDecimal.one.divideAndRound(ExactDecimal.zero, decimals: 2),
        throwsArgumentError,
      );
      expect(ExactDecimal.tryParseCanonical(''), isNull);
      expect(ExactDecimal.tryParseCanonical('abc'), isNull);
      expect(ExactDecimal.tryParseCanonical('1e401'), isNull);
      expect(ExactDecimal.tryParseCanonical('1e-401'), isNull);
      expect(ExactDecimal.fromDouble(double.nan), isNull);
      expect(ExactDecimal.fromDouble(double.infinity), isNull);
      expect(ExactDecimal.fromDouble(-0.0), equals(ExactDecimal.zero));
    });
  });

  group('NumberSanitizer.normalizeNumberString', () {
    test('normalizes COP/LatAm thousands and decimals', () {
      expect(NumberSanitizer.normalizeNumberString('50.000'), '50000');
      expect(NumberSanitizer.normalizeNumberString('1.250.000'), '1250000');
      expect(
        NumberSanitizer.normalizeNumberString('1.250.000,50'),
        '1250000.50',
      );
      expect(NumberSanitizer.normalizeNumberString('19,5'), '19.5');
      expect(NumberSanitizer.normalizeNumberString('0,125'), '0.125');
      expect(NumberSanitizer.normalizeNumberString('0.125'), '0.125');
      expect(NumberSanitizer.normalizeNumberString('.5'), '0.5');
      expect(NumberSanitizer.normalizeNumberString(',5'), '0.5');
    });

    test('normalizes US thousands and decimals', () {
      expect(NumberSanitizer.normalizeNumberString('50,000'), '50000');
      expect(NumberSanitizer.normalizeNumberString('1,250,000'), '1250000');
      expect(
        NumberSanitizer.normalizeNumberString('1,250,000.50'),
        '1250000.50',
      );
      expect(NumberSanitizer.normalizeNumberString('50.00'), '50.00');
      expect(NumberSanitizer.normalizeNumberString('19.5'), '19.5');
    });

    test('strips currency symbols, codes, and NBSP whitespace safely', () {
      expect(NumberSanitizer.normalizeNumberString(r'$ 50.000'), '50000');
      expect(NumberSanitizer.normalizeNumberString(r'$50000'), '50000');
      expect(NumberSanitizer.normalizeNumberString('COP 1.200.000'), '1200000');
      expect(NumberSanitizer.normalizeNumberString('1.200.000 COP'), '1200000');
      expect(
        NumberSanitizer.normalizeNumberString('US\$\u00A01,250.50'),
        '1250.50',
      );
      expect(NumberSanitizer.normalizeNumberString(r'-$ 50.000'), '-50000');
      expect(NumberSanitizer.normalizeNumberString(r'$-50.000'), '-50000');
      expect(NumberSanitizer.normalizeNumberString(r'+$50'), '50');
    });

    test('rejects malformed, ambiguous, or multi-sign inputs', () {
      expect(NumberSanitizer.normalizeNumberString(null), isNull);
      expect(NumberSanitizer.normalizeNumberString(''), isNull);
      expect(NumberSanitizer.normalizeNumberString('   '), isNull);
      expect(NumberSanitizer.normalizeNumberString('abc'), isNull);
      expect(NumberSanitizer.normalizeNumberString('NaN'), isNull);
      expect(NumberSanitizer.normalizeNumberString('Infinity'), isNull);
      expect(NumberSanitizer.normalizeNumberString('50 000'), isNull);
      expect(NumberSanitizer.normalizeNumberString(r'-$-50'), isNull);
      expect(NumberSanitizer.normalizeNumberString('12.34.56'), isNull);
      expect(NumberSanitizer.normalizeNumberString('12,34,56'), isNull);
      expect(NumberSanitizer.normalizeNumberString('12,34.56'), isNull);
      expect(NumberSanitizer.normalizeNumberString('12.34.56,78'), isNull);
      expect(NumberSanitizer.normalizeNumberString(',.5'), isNull);
      expect(NumberSanitizer.normalizeNumberString('10.'), isNull);
      expect(NumberSanitizer.normalizeNumberString('10,'), isNull);
      expect(NumberSanitizer.normalizeNumberString('.'), isNull);
    });
  });

  group('NumberSanitizer.tryParse', () {
    test('parses localized values accurately', () {
      expect(NumberSanitizer.tryParse('123.45'), 123.45);
      expect(NumberSanitizer.tryParse('123,45'), 123.45);
      expect(NumberSanitizer.tryParse('0,99'), 0.99);
      expect(NumberSanitizer.tryParse('  500,25  '), 500.25);
      expect(NumberSanitizer.tryParse('50.000'), 50000.0);
      expect(NumberSanitizer.tryParse('1.250.000'), 1250000.0);
      expect(NumberSanitizer.tryParse('1.250.000,50'), 1250000.5);
      expect(NumberSanitizer.tryParse('1,250,000.50'), 1250000.5);
      expect(NumberSanitizer.tryParse(r'$50.000'), 50000.0);
      expect(NumberSanitizer.tryParse('19,5'), 19.5);
      expect(NumberSanitizer.tryParse('-0'), 0.0);
    });

    test(
      'enforces commercial limit and rejects non-finite or overflow values',
      () {
        expect(NumberSanitizer.tryParse('999999999999.99'), 999999999999.99);
        expect(NumberSanitizer.tryParse('1000000000000'), isNull);
        expect(NumberSanitizer.tryParse('1e308'), isNull);
        expect(
          NumberSanitizer.tryParse('1e308', enforceCommercialLimit: false),
          1e308,
        );
        expect(NumberSanitizer.tryParse('NaN'), isNull);
        expect(NumberSanitizer.tryParse('Infinity'), isNull);
        expect(NumberSanitizer.tryParse('-Infinity'), isNull);
        expect(NumberSanitizer.tryParse('1e401'), isNull);
      },
    );

    test('returns null for empty, null, or non-numeric inputs', () {
      expect(NumberSanitizer.tryParse(''), isNull);
      expect(NumberSanitizer.tryParse('   '), isNull);
      expect(NumberSanitizer.tryParse(null), isNull);
      expect(NumberSanitizer.tryParse('abc'), isNull);
      expect(NumberSanitizer.tryParse('12.34.56'), isNull);
      expect(NumberSanitizer.tryParse('12,34,56'), isNull);
    });
  });

  group('NumberSanitizer.roundCommercial', () {
    test('rounds 1.005 half-up to 1.01 and eliminates binary drift', () {
      expect(NumberSanitizer.roundCommercial(1.005, decimals: 2), 1.01);
      expect(NumberSanitizer.roundCommercial(0.1 + 0.2, decimals: 2), 0.3);
      expect(
        NumberSanitizer.roundCommercial(double.nan, decimals: 2).isNaN,
        isTrue,
      );
      expect(
        NumberSanitizer.roundCommercial(double.infinity, decimals: 2),
        double.infinity,
      );
    });

    test('supports decimals 0, 1, 2, and 4 accurately', () {
      expect(NumberSanitizer.roundCommercial(123.4, decimals: 0), 123.0);
      expect(NumberSanitizer.roundCommercial(123.5, decimals: 0), 124.0);
      expect(NumberSanitizer.roundCommercial(1.25, decimals: 1), 1.3);
      expect(NumberSanitizer.roundCommercial(123.456, decimals: 2), 123.46);
      expect(NumberSanitizer.roundCommercial(123.454, decimals: 2), 123.45);
      expect(NumberSanitizer.roundCommercial(1.23455, decimals: 4), 1.2346);
      expect(NumberSanitizer.roundCommercial(-0.001, decimals: 2), 0.0);
    });

    test('throws on negative decimals', () {
      expect(
        () => NumberSanitizer.roundCommercial(1.5, decimals: -1),
        throwsArgumentError,
      );
    });
  });
}
