import 'package:flutter_test/flutter_test.dart';
import 'package:numix/features/discount_calculator/providers/discount_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('DiscountCalculatorProvider', () {
    late DiscountCalculatorProvider provider;
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      provider = DiscountCalculatorProvider(prefs);
    });

    test('initial values are null and no listeners fire on construction', () {
      expect(provider.finalPrice, isNull);
      expect(provider.savedAmount, isNull);
      expect(provider.subtotal, isNull);
      expect(provider.taxAmount, isNull);
      expect(provider.errorMessage, isNull);
      expect(provider.discountType, DiscountType.percentage);
      expect(provider.taxInput, '');
    });

    test('calculates simple percentage discount correctly', () {
      provider.calculateDiscount(
        originalPriceStr: '100',
        primaryDiscountStr: '20',
      );

      expect(provider.errorMessage, isNull);
      expect(provider.savedAmount, 20.0);
      expect(provider.subtotal, 80.0);
      expect(provider.taxAmount, 0.0);
      expect(provider.finalPrice, 80.0);
    });

    test(
      'guarantees penny reconciliation: savedAmount + subtotal == originalPrice',
      () {
        provider.calculateDiscount(
          originalPriceStr: '100.01',
          primaryDiscountStr: '50',
        );

        expect(provider.errorMessage, isNull);
        expect(provider.originalPrice, 100.01);
        expect(provider.savedAmount, 50.01);
        expect(provider.subtotal, 50.0);
        expect(
          (provider.savedAmount! * 100).round() +
              (provider.subtotal! * 100).round(),
          (provider.originalPrice! * 100).round(),
        );
      },
    );

    test(
      'calculates sequential percentage discount and boundary percentages',
      () {
        provider.calculateDiscount(
          originalPriceStr: '100',
          primaryDiscountStr: '20',
          additionalDiscountStr: '10',
        );
        expect(provider.savedAmount, 28.0);
        expect(provider.subtotal, 72.0);
        expect(provider.finalPrice, 72.0);

        provider.calculateDiscount(
          originalPriceStr: '100',
          primaryDiscountStr: '0',
        );
        expect(provider.savedAmount, 0.0);
        expect(provider.subtotal, 100.0);

        provider.calculateDiscount(
          originalPriceStr: '100',
          primaryDiscountStr: '100',
        );
        expect(provider.savedAmount, 100.0);
        expect(provider.subtotal, 0.0);
      },
    );

    test('recalculates immediately when setDiscountType changes', () {
      provider.calculateDiscount(
        originalPriceStr: '200',
        primaryDiscountStr: '20',
      );
      expect(provider.finalPrice, 160.0);

      provider.setDiscountType(DiscountType.fixedAmount);
      expect(provider.discountType, DiscountType.fixedAmount);
      expect(provider.savedAmount, 20.0);
      expect(provider.finalPrice, 180.0);
    });

    test('treats whitespace-only optional fields as zero', () {
      provider.calculateDiscount(
        originalPriceStr: '100',
        primaryDiscountStr: '20',
        additionalDiscountStr: '   ',
        taxStr: '   ',
      );

      expect(provider.errorMessage, isNull);
      expect(provider.savedAmount, 20.0);
      expect(provider.taxAmount, 0.0);
      expect(provider.finalPrice, 80.0);
    });

    test('calculates fixed amount discount and tax correctly', () {
      provider.setDiscountType(DiscountType.fixedAmount);
      provider.calculateDiscount(
        originalPriceStr: '150',
        primaryDiscountStr: '30',
        additionalDiscountStr: '15',
        taxStr: '10',
      );

      expect(provider.errorMessage, isNull);
      expect(provider.savedAmount, 45.0);
      expect(provider.subtotal, 105.0);
      expect(provider.taxAmount, 10.5);
      expect(provider.finalPrice, 115.5);
    });

    test('validates errors, negatives, >100%, and commercial limits', () {
      provider.calculateDiscount(
        originalPriceStr: 'abc',
        primaryDiscountStr: '10',
      );
      expect(provider.errorMessage, 'Valores numéricos inválidos');

      provider.calculateDiscount(
        originalPriceStr: '-100',
        primaryDiscountStr: '20',
      );
      expect(provider.errorMessage, 'Los valores no pueden ser negativos');

      provider.calculateDiscount(
        originalPriceStr: '100',
        primaryDiscountStr: '110',
      );
      expect(
        provider.errorMessage,
        'Los porcentajes de descuento no pueden exceder 100%',
      );

      provider.calculateDiscount(
        originalPriceStr: '1000000000000',
        primaryDiscountStr: '10',
      );
      expect(
        provider.errorMessage,
        'El valor excede el límite comercial permitido',
      );

      provider.calculateDiscount(
        originalPriceStr: '999999999999',
        primaryDiscountStr: '0',
        taxStr: '20',
      );
      expect(
        provider.errorMessage,
        'El valor excede el límite comercial permitido',
      );

      provider.setDiscountType(DiscountType.fixedAmount);
      provider.calculateDiscount(
        originalPriceStr: '100',
        primaryDiscountStr: '120',
      );
      expect(
        provider.errorMessage,
        'El descuento no puede ser mayor al precio original',
      );
      expect(provider.finalPrice, isNull);
    });

    test('empty required inputs clear results without error', () {
      provider.calculateDiscount(
        originalPriceStr: '100',
        primaryDiscountStr: '20',
      );
      expect(provider.finalPrice, 80.0);

      provider.calculateDiscount(
        originalPriceStr: '',
        primaryDiscountStr: '20',
      );
      expect(provider.errorMessage, isNull);
      expect(provider.finalPrice, isNull);
      expect(provider.savedAmount, isNull);
    });

    test(
      'applies defaultTax initially and on clear without overriding draft',
      () async {
        final seeded = DiscountCalculatorProvider(prefs, defaultTax: 19.0);
        expect(seeded.taxInput, '19');

        seeded.updateDefaultTax(16.0);
        expect(seeded.taxInput, '16');

        seeded.calculateDiscount(
          originalPriceStr: '100',
          primaryDiscountStr: '0',
          taxStr: '5',
        );
        seeded.updateDefaultTax(19.0);
        expect(seeded.taxInput, '5');
        expect(seeded.finalPrice, 105.0);

        seeded.clear();
        expect(seeded.finalPrice, isNull);
        expect(seeded.taxInput, '19');

        final invalidDefault = DiscountCalculatorProvider(
          prefs,
          defaultTax: -5,
        );
        expect(invalidDefault.taxInput, '');
      },
    );

    test(
      'persists and loads data from SharedPreferences with COP formatting',
      () async {
        provider.calculateDiscount(
          originalPriceStr: '1.250.000,50',
          primaryDiscountStr: '10',
        );

        final reloaded = DiscountCalculatorProvider(prefs, defaultTax: 19.0);
        expect(reloaded.originalPriceInput, '1.250.000,50');
        expect(reloaded.primaryDiscountInput, '10');
        expect(reloaded.additionalDiscountInput, '');
        expect(reloaded.taxInput, '');
        expect(reloaded.originalPrice, 1250000.5);
        expect(reloaded.savedAmount, 125000.05);
        expect(reloaded.finalPrice, 1125000.45);
      },
    );
  });
}
