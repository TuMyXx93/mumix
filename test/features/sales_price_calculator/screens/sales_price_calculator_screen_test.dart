import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numix/features/sales_price_calculator/providers/sales_price_provider.dart';
import 'package:numix/features/sales_price_calculator/screens/sales_price_calculator_screen.dart';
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
            ChangeNotifierProvider(create: (_) => SalesPriceProvider(prefs)),
            ChangeNotifierProvider.value(value: settingsProvider),
          ],
          child: const MaterialApp(home: SalesPriceCalculatorScreen()),
        ),
      );

      final costField = find.widgetWithText(
        TextFormField,
        'Costo Base del Producto',
      );
      await tester.enterText(costField, r'$ 50.000');

      final profitField = find.widgetWithText(
        TextFormField,
        'Porcentaje de Ganancia (%)',
      );
      await tester.enterText(profitField, '20');

      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.textContaining(r'$ 60.000,00'), findsWidgets);

      await settingsProvider.setCurrencySymbol('COP');
      await tester.pumpAndSettle();

      expect(find.textContaining('COP 60.000,00'), findsWidgets);
    },
  );

  testWidgets('restores defaultTax and preserves it on refresh', (
    tester,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final salesProvider = SalesPriceProvider(prefs, defaultTax: 19);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: salesProvider),
          ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
        ],
        child: const MaterialApp(home: SalesPriceCalculatorScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final taxField = find.widgetWithText(
      TextFormField,
      'Impuestos / IVA (%) (Opcional)',
    );
    expect(tester.widget<TextFormField>(taxField).controller!.text, '19');

    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pumpAndSettle();

    expect(tester.widget<TextFormField>(taxField).controller!.text, '19');
    expect(salesProvider.finalPrice, isNull);
  });
}
