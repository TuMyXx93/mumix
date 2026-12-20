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
    'renders TextField inputs without dead TextFormField, pastes COP values, and reacts to currency changes',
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

      expect(find.byType(TextFormField), findsNothing);
      expect(find.byType(TextField), findsNWidgets(3));

      final costField = find.widgetWithText(
        TextField,
        'Costo Base del Producto',
      );
      await tester.enterText(costField, r'$ 50.000');

      final profitField = find.widgetWithText(
        TextField,
        'Porcentaje de Ganancia (%)',
      );
      await tester.enterText(profitField, '20');

      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.text('Precio Final (Venta)'), findsOneWidget);
      expect(
        find.ancestor(
          of: find.text(r'$ 60.000,00'),
          matching: find.byType(FittedBox),
        ),
        findsOneWidget,
      );

      await settingsProvider.setCurrencySymbol('COP');
      await tester.pumpAndSettle();

      expect(
        find.ancestor(
          of: find.text('COP 60.000,00'),
          matching: find.byType(FittedBox),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'restores defaultTax and clears cleanly without debounce rewrite after refresh',
    (tester) async {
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
        TextField,
        'Impuestos / IVA (%) (Opcional)',
      );
      final costField = find.widgetWithText(
        TextField,
        'Costo Base del Producto',
      );
      expect(tester.widget<TextField>(taxField).controller!.text, '19');

      await tester.enterText(costField, '100');
      await tester.tap(find.byTooltip('Limpiar todo'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(tester.widget<TextField>(costField).controller!.text, isEmpty);
      expect(tester.widget<TextField>(taxField).controller!.text, '19');
      expect(salesProvider.costInput, isEmpty);
      expect(salesProvider.finalPrice, isNull);
    },
  );

  testWidgets('renders 2-panel adaptive layout at 840x400 without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(840, 400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SalesPriceProvider(prefs)),
          ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
        ],
        child: const MaterialApp(home: SalesPriceCalculatorScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Resumen Financiero'), findsOneWidget);
    final inputsRect = tester.getRect(
      find.widgetWithText(TextField, 'Costo Base del Producto'),
    );
    final summaryRect = tester.getRect(find.text('Resumen Financiero'));
    expect(summaryRect.left, greaterThan(inputsRect.right));
  });
}
