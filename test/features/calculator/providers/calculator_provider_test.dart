import 'package:flutter_test/flutter_test.dart';
import 'package:numix/features/calculator/providers/calculator_provider.dart';

void _type(CalculatorProvider provider, String seq) {
  for (var i = 0; i < seq.length; i++) {
    provider.append(seq[i]);
  }
}

void main() {
  group('CalculatorProvider', () {
    late CalculatorProvider provider;

    setUp(() {
      provider = CalculatorProvider();
    });

    test('initial state is clean', () {
      expect(provider.expression, isEmpty);
      expect(provider.result, '0');
      expect(provider.hasError, isFalse);
    });

    test('performs simple addition and preview calculation', () {
      _type(provider, '1+2');
      expect(provider.expression, '1+2');
      expect(provider.result, '3');
    });

    test('executes final calculation on calculate()', () {
      _type(provider, '5×4');
      provider.calculate();
      expect(provider.expression, '20');
      expect(provider.result, '20');
      expect(provider.hasError, isFalse);
    });

    test(
      'handles division and decimal values cleanly without trailing zeros',
      () {
        _type(provider, '10÷2');
        provider.calculate();
        expect(provider.result, '5');

        provider.clear();
        _type(provider, '5÷2');
        provider.calculate();
        expect(provider.result, '2.5');
      },
    );

    test('computes commercial percentages correctly', () {
      _type(provider, '50%');
      provider.calculate();
      expect(provider.result, '0.5');

      provider.clear();
      _type(provider, '200+10%');
      provider.calculate();
      expect(provider.result, '220');

      provider.clear();
      _type(provider, '200-10%');
      provider.calculate();
      expect(provider.result, '180');

      provider.clear();
      _type(provider, '200×10%');
      provider.calculate();
      expect(provider.result, '20');

      provider.clear();
      _type(provider, '200÷50%');
      provider.calculate();
      expect(provider.result, '400');

      provider.clear();
      _type(provider, '100+50+10%');
      provider.calculate();
      expect(provider.result, '165');

      provider.clear();
      _type(provider, '100+10%+10%');
      provider.calculate();
      expect(provider.result, '121');

      provider.clear();
      _type(provider, '-50%');
      provider.calculate();
      expect(provider.result, '-0.5');
    });

    test('blocks invalid % placement and digits immediately after %', () {
      provider.append('%');
      expect(provider.expression, isEmpty);

      _type(provider, '50%');
      provider.append('%');
      provider.append('2');
      provider.append('.');
      expect(provider.expression, '50%');
    });

    test('treats transient division by zero in preview safely (5÷0.5)', () {
      _type(provider, '5÷0');
      expect(provider.hasError, isFalse);
      expect(provider.expression, '5÷0');

      provider.append('.');
      expect(provider.hasError, isFalse);
      expect(provider.expression, '5÷0.');

      provider.append('5');
      expect(provider.hasError, isFalse);
      expect(provider.result, '10');
    });

    test('handles division by zero as terminal Error on calculate()', () {
      _type(provider, '5÷0');
      provider.calculate();
      expect(provider.result, 'Error');
      expect(provider.hasError, isTrue);

      provider.append('2');
      expect(provider.hasError, isFalse);
      expect(provider.expression, '2');
      expect(provider.result, '2');
    });

    test('handles malformed expression safely (5+ -> Error)', () {
      _type(provider, '5+');
      provider.calculate();
      expect(provider.result, 'Error');
      expect(provider.hasError, isTrue);
    });

    test('protects leading unary minus from binary operator replacement', () {
      provider.append('-');
      provider.append('×');
      provider.append('÷');
      provider.append('+');
      expect(provider.expression, '-');

      provider.append('5');
      expect(provider.result, '-5');
    });

    test('recomputes preview when delete() leaves trailing operator', () {
      _type(provider, '12+3');
      expect(provider.result, '15');

      provider.delete();
      expect(provider.expression, '12+');
      expect(provider.result, '12');

      provider.delete();
      expect(provider.expression, '12');
      expect(provider.result, '12');

      provider.clear();
      _type(provider, '-5');
      provider.delete();
      expect(provider.expression, '-');
      expect(provider.result, '0');

      provider.delete();
      expect(provider.expression, isEmpty);
      expect(provider.result, '0');
    });

    test('formats very small values and avoids -0 output', () {
      _type(provider, '1÷10000000');
      provider.calculate();
      expect(provider.result, '1e-7');

      provider.clear();
      _type(provider, '-1×0');
      provider.calculate();
      expect(provider.result, '0');
      expect(provider.result, isNot('-0'));

      provider.clear();
      _type(provider, '0.1+0.2');
      provider.calculate();
      expect(provider.result, '0.3');
    });

    test(
      'continues calculations accurately after scientific notation results',
      () {
        _type(provider, '1÷10000000');
        provider.calculate();
        expect(provider.result, '1e-7');

        provider.append('.');
        expect(provider.expression, '1e-7');

        _type(provider, '×10');
        provider.calculate();
        expect(provider.result, '0.000001');

        provider.clear();
        _type(provider, '1÷10000000');
        provider.calculate();
        _type(provider, '+1');
        provider.calculate();
        expect(provider.result, '1.0000001');

        provider.clear();
        _type(provider, '1000000×1000000');
        provider.calculate();
        expect(provider.result, '1e+12');
        _type(provider, '×2');
        provider.calculate();
        expect(provider.result, '2e+12');
      },
    );

    test(
      'handles percentage non-finite base and malformed scientific tokens safely',
      () {
        _type(provider, '5÷0+10%');
        provider.calculate();
        expect(provider.result, 'Error');
        expect(provider.hasError, isTrue);

        provider.clear();
        _type(provider, '1e');
        provider.calculate();
        expect(provider.result, 'Error');
        expect(provider.hasError, isTrue);

        provider.clear();
        _type(provider, '1e-');
        provider.calculate();
        expect(provider.result, 'Error');
        expect(provider.hasError, isTrue);
      },
    );

    test(
      'prevents duplicate dots, replaces binary operators, handles 00 and .',
      () {
        _type(provider, '5..2+×');
        expect(provider.expression, '5.2×');

        provider.clear();
        provider.append('.');
        expect(provider.expression, '0.');

        provider.clear();
        provider.append('00');
        expect(provider.expression, '0');
      },
    );
  });
}
