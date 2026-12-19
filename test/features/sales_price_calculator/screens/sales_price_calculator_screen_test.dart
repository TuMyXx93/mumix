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

  testWidgets('SalesPriceCalculatorScreen renders inputs and computes price correctly', (tester) async {
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SalesPriceProvider(prefs)),
          ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
        ],
        child: const MaterialApp(
          home: SalesPriceCalculatorScreen(),
        ),
      ),
    );

    expect(find.text('Precio de Venta'), findsOneWidget);
    expect(find.text('Costo Base del Producto'), findsOneWidget);
    expect(find.text('Porcentaje de Ganancia (%)'), findsOneWidget);

    // Enter Cost = 100
    final costField = find.widgetWithText(TextFormField, 'Costo Base del Producto');
    await tester.enterText(costField, '100');

    // Enter Profit % = 20
    final profitField = find.widgetWithText(TextFormField, 'Porcentaje de Ganancia (%)');
    await tester.enterText(profitField, '20');

    // Advance past 350ms debouncer
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.textContaining('120'), findsWidgets);
  });
}
