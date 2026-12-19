import 'package:flutter_test/flutter_test.dart';
import 'package:numix/features/sales_price_calculator/providers/sales_price_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SalesPriceProvider', () {
    late SalesPriceProvider provider;
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      provider = SalesPriceProvider(prefs);
    });

    test('initial values are clean and taxInput defaults to empty string', () {
      expect(provider.baseSalePrice, isNull);
      expect(provider.finalPrice, isNull);
      expect(provider.profitAmount, isNull);
      expect(provider.taxAmount, isNull);
      expect(provider.errorMessage, isNull);
      expect(provider.marginType, MarginType.markup);
      expect(provider.taxInput, '');
    });

    test('calculates markup with and without tax', () {
      provider.calculatePrice(costStr: '100', profitPercentStr: '20');
      expect(provider.errorMessage, isNull);
      expect(provider.profitAmount, 20.0);
      expect(provider.baseSalePrice, 120.0);
      expect(provider.taxAmount, 0.0);
      expect(provider.finalPrice, 120.0);

      provider.calculatePrice(
        costStr: '100',
        profitPercentStr: '20',
        taxStr: '10',
      );
      expect(provider.taxAmount, 12.0);
      expect(provider.finalPrice, 132.0);
    });

    test(
      'calculates extreme gross margin exactly (cost=1e6, margin=99.99%)',
      () {
        provider.setMarginType(MarginType.margin);
        provider.calculatePrice(costStr: '1000000', profitPercentStr: '99.99');

        expect(provider.errorMessage, isNull);
        expect(provider.baseSalePrice, 10000000000.0);
        expect(provider.profitAmount, 9999000000.0);
        expect(provider.finalPrice, 10000000000.0);
      },
    );

    test('calculates 0% margin and rejects >= 100% margin', () {
      provider.setMarginType(MarginType.margin);
      provider.calculatePrice(costStr: '80', profitPercentStr: '0');
      expect(provider.baseSalePrice, 80.0);
      expect(provider.profitAmount, 0.0);

      provider.calculatePrice(costStr: '100', profitPercentStr: '100');
      expect(
        provider.errorMessage,
        'El margen sobre venta debe ser menor a 100%',
      );
      expect(provider.finalPrice, isNull);
    });

    test('recalculates immediately when setMarginType changes', () {
      provider.calculatePrice(costStr: '80', profitPercentStr: '20');
      expect(provider.baseSalePrice, 96.0);

      provider.setMarginType(MarginType.margin);
      expect(provider.marginType, MarginType.margin);
      expect(provider.baseSalePrice, 100.0);
      expect(provider.profitAmount, 20.0);
    });

    test('treats whitespace-only taxStr as zero', () {
      provider.calculatePrice(
        costStr: '100',
        profitPercentStr: '20',
        taxStr: '   ',
      );
      expect(provider.errorMessage, isNull);
      expect(provider.taxAmount, 0.0);
      expect(provider.finalPrice, 120.0);
    });

    test('validates invalid, negative, and out-of-limit values', () {
      provider.calculatePrice(costStr: 'abc', profitPercentStr: '20');
      expect(provider.errorMessage, 'Valores numéricos inválidos');

      provider.calculatePrice(costStr: '100', profitPercentStr: '-10');
      expect(provider.errorMessage, 'Los valores no pueden ser negativos');

      provider.calculatePrice(costStr: '1000000000000', profitPercentStr: '10');
      expect(
        provider.errorMessage,
        'El valor excede el límite comercial permitido',
      );

      provider.setMarginType(MarginType.margin);
      provider.calculatePrice(
        costStr: '100000000000',
        profitPercentStr: '99.99',
      );
      expect(
        provider.errorMessage,
        'El valor excede el límite comercial permitido',
      );
    });

    test('empty required inputs clear results without error', () {
      provider.calculatePrice(costStr: '100', profitPercentStr: '20');
      expect(provider.finalPrice, 120.0);

      provider.calculatePrice(costStr: '', profitPercentStr: '20');
      expect(provider.errorMessage, isNull);
      expect(provider.finalPrice, isNull);
      expect(provider.baseSalePrice, isNull);
    });

    test(
      'applies defaultTax initially and on clear without overriding draft',
      () {
        final seeded = SalesPriceProvider(prefs, defaultTax: 19.0);
        expect(seeded.taxInput, '19');

        seeded.updateDefaultTax(16.0);
        expect(seeded.taxInput, '16');

        seeded.calculatePrice(
          costStr: '100',
          profitPercentStr: '0',
          taxStr: '5',
        );
        seeded.updateDefaultTax(19.0);
        expect(seeded.taxInput, '5');
        expect(seeded.finalPrice, 105.0);

        seeded.clear();
        expect(seeded.finalPrice, isNull);
        expect(seeded.taxInput, '19');

        final invalidDefault = SalesPriceProvider(
          prefs,
          defaultTax: double.nan,
        );
        expect(invalidDefault.taxInput, '');
      },
    );

    test(
      'persists and loads data from SharedPreferences with comma decimals',
      () {
        provider.calculatePrice(costStr: '50,50', profitPercentStr: '10');

        final reloaded = SalesPriceProvider(prefs, defaultTax: 19.0);
        expect(reloaded.costInput, '50,50');
        expect(reloaded.profitPercentInput, '10');
        expect(reloaded.taxInput, '');
        expect(reloaded.baseSalePrice, 55.55);
        expect(reloaded.finalPrice, 55.55);
      },
    );
  });
}
