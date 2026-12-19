import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numix/core/utils/commercial_number_input_formatter.dart';

TextEditingValue _apply(
  CommercialNumberInputFormatter formatter,
  String oldText,
  String newText,
) {
  return formatter.formatEditUpdate(
    TextEditingValue(
      text: oldText,
      selection: TextSelection.collapsed(offset: oldText.length),
    ),
    TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    ),
  );
}

void main() {
  group('CommercialNumberInputFormatter', () {
    late CommercialNumberInputFormatter formatter;

    setUp(() {
      formatter = CommercialNumberInputFormatter();
    });

    test('supports progressive live typing with dot or comma', () {
      expect(_apply(formatter, '', '1').text, '1');
      expect(_apply(formatter, '1', '10').text, '10');
      expect(_apply(formatter, '10', '10.').text, '10.');
      expect(_apply(formatter, '10.', '10.5').text, '10.5');
      expect(_apply(formatter, '10.5', '10.50').text, '10.50');
      expect(_apply(formatter, '10', '10,').text, '10,');
      expect(_apply(formatter, '10,', '10,50').text, '10,50');
      expect(_apply(formatter, '', '.').text, '.');
      expect(_apply(formatter, '10.50', '').text, '');
    });

    test(
      'preserves oldValue when typing a third decimal digit or extra dot',
      () {
        expect(_apply(formatter, '10.50', '10.505').text, '10.50');
        expect(_apply(formatter, '1.50', '1.505').text, '1.50');
        expect(_apply(formatter, '10.', '10..').text, '10.');
        expect(_apply(formatter, '10.5', '10.5.').text, '10.5');
      },
    );

    test('normalizes pasted COP and US formatted values cleanly', () {
      final p1 = _apply(formatter, '', '50.000');
      expect(p1.text, '50000');
      expect(p1.selection, const TextSelection.collapsed(offset: 5));

      final p2 = _apply(formatter, '', '1.250.000');
      expect(p2.text, '1250000');
      expect(p2.selection, const TextSelection.collapsed(offset: 7));

      expect(_apply(formatter, '', r'$50000').text, '50000');
      expect(_apply(formatter, '', r'$50.000').text, '50000');
      expect(_apply(formatter, '', r'$ 1.250.000,50').text, '1250000.50');
      expect(_apply(formatter, '', '1,250,000.50').text, '1250000.50');
      expect(_apply(formatter, '', '1000.505').text, '1000.51');
    });

    test('rejects non-numeric, negative, and out-of-limit values', () {
      expect(_apply(formatter, '100', 'abc').text, '100');
      expect(_apply(formatter, '', 'abc').text, '');
      expect(_apply(formatter, '100', '-50').text, '100');
      expect(_apply(formatter, '', '1000000000000').text, '');
      expect(_apply(formatter, '10', '1000000000000').text, '10');
      expect(_apply(formatter, '10', '999999999999.999').text, '10');
      expect(_apply(formatter, '10', '10a').text, '10');
    });

    test('handles replacing text with formatted value of length old + 1', () {
      final result = formatter.formatEditUpdate(
        const TextEditingValue(
          text: '500',
          selection: TextSelection(baseOffset: 0, extentOffset: 3),
        ),
        const TextEditingValue(
          text: r'$500',
          selection: TextSelection.collapsed(offset: 4),
        ),
      );
      expect(result.text, '500');
    });

    test('respects custom maxDecimals and maxValue', () {
      final taxFormatter = CommercialNumberInputFormatter(
        maxDecimals: 2,
        maxValue: 999.99,
      );
      expect(_apply(taxFormatter, '', '19,5').text, '19,5');
      expect(_apply(taxFormatter, '19', '199').text, '199');
      expect(_apply(taxFormatter, '999', '1000').text, '999');

      final intFormatter = CommercialNumberInputFormatter(maxDecimals: 0);
      expect(_apply(intFormatter, '', '12').text, '12');
      expect(_apply(intFormatter, '12', '12.').text, '12');
      expect(_apply(intFormatter, '', '12.6').text, '13');
    });
  });
}
