import 'package:flutter_test/flutter_test.dart';
import 'package:numix/features/calculator/providers/calculator_provider.dart';

void main() {
  group('CalculatorProvider', () {
    late CalculatorProvider provider;

    setUp(() {
      provider = CalculatorProvider();
    });

    test('initial state is clean', () {
      expect(provider.expression, isEmpty);
      expect(provider.result, '0');
    });

    test('performs simple addition and preview calculation', () {
      provider.append('1');
      provider.append('+');
      provider.append('2');

      expect(provider.expression, '1+2');
      expect(provider.result, '3');
    });

    test('executes final calculation on calculate()', () {
      provider.append('5');
      provider.append('×');
      provider.append('4');
      provider.calculate();

      expect(provider.expression, '20');
      expect(provider.result, '20');
    });

    test('handles division correctly', () {
      provider.append('1');
      provider.append('0');
      provider.append('÷');
      provider.append('2');
      provider.calculate();

      expect(provider.result, '5');
    });

    test('handles decimal values cleanly without trailing zeros', () {
      provider.append('5');
      provider.append('÷');
      provider.append('2');
      provider.calculate();

      expect(provider.result, '2.5');
    });

    test('delete removes last character', () {
      provider.append('1');
      provider.append('2');
      provider.append('3');
      provider.delete();

      expect(provider.expression, '12');
    });

    test('clear resets expression and result', () {
      provider.append('9');
      provider.append('+');
      provider.append('9');
      provider.clear();

      expect(provider.expression, isEmpty);
      expect(provider.result, '0');
    });

    test('handles division by zero as Error', () {
      provider.append('5');
      provider.append('÷');
      provider.append('0');
      provider.calculate();

      expect(provider.result, 'Error');
    });

    test('handles malformed expression safely', () {
      provider.append('5');
      provider.append('+');
      provider.calculate();

      expect(provider.result, 'Error');
    });
  });
}
