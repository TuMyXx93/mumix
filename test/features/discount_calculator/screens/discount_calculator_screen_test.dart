import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numix/features/discount_calculator/providers/discount_provider.dart';
import 'package:numix/features/discount_calculator/screens/discount_calculator_screen.dart';
import 'package:numix/features/settings/providers/settings_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'renders inputs, pastes COP values, and reacts to currency changes',
    (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final settingsProvider = SettingsProvider(prefs);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => DiscountCalculatorProvider(prefs),
            ),
            ChangeNotifierProvider.value(value: settingsProvider),
          ],
          child: const MaterialApp(home: DiscountCalculatorScreen()),
        ),
      );

      final originalPriceField = find.widgetWithText(
        TextFormField,
        'Precio Original',
      );
      await tester.enterText(originalPriceField, r'$ 50.000');

      final discountField = find.widgetWithText(
        TextFormField,
        'Descuento Principal (%)',
      );
      await tester.enterText(discountField, '20');

      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.textContaining(r'$ 40.000,00'), findsWidgets);

      await settingsProvider.setCurrencySymbol('COP');
      await tester.pumpAndSettle();

      expect(find.textContaining('COP 40.000,00'), findsWidgets);
    },
  );

  testWidgets(
    'restores defaultTax without overwriting draft and resets on refresh',
    (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final discountProvider = DiscountCalculatorProvider(
        prefs,
        defaultTax: 19,
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: discountProvider),
            ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
          ],
          child: const MaterialApp(home: DiscountCalculatorScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final taxField = find.widgetWithText(
        TextFormField,
        'Impuestos / IVA (%) (Opcional)',
      );
      expect(tester.widget<TextFormField>(taxField).controller!.text, '19');

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Precio Original'),
        '100',
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pumpAndSettle();

      expect(tester.widget<TextFormField>(taxField).controller!.text, '19');
      expect(discountProvider.finalPrice, isNull);
    },
  );
}
