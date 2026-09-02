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

  testWidgets('DiscountCalculatorScreen renders inputs and computes discount correctly', (tester) async {
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => DiscountCalculatorProvider(prefs)),
          ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
        ],
        child: const MaterialApp(
          home: DiscountCalculatorScreen(),
        ),
      ),
    );

    expect(find.text('Calculadora de Descuentos'), findsOneWidget);
    expect(find.text('Precio Original'), findsOneWidget);

    // Enter original price = 100
    final originalPriceField = find.widgetWithText(TextFormField, 'Precio Original');
    await tester.enterText(originalPriceField, '100');

    // Enter discount % = 20
    final discountField = find.widgetWithText(TextFormField, 'Descuento Principal (%)');
    await tester.enterText(discountField, '20');

    // Advance past 350ms debouncer
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.textContaining('80'), findsWidgets);
  });
}
