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
    'renders TextField inputs without dead TextFormField, pastes COP values, and reacts to currency changes',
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

      expect(find.byType(TextFormField), findsNothing);
      expect(find.byType(TextField), findsNWidgets(4));

      final originalPriceField = find.widgetWithText(
        TextField,
        'Precio Original',
      );
      await tester.enterText(originalPriceField, r'$ 50.000');

      final discountField = find.widgetWithText(
        TextField,
        'Descuento Principal (%)',
      );
      await tester.enterText(discountField, '20');

      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.text('Precio Final a Pagar'), findsOneWidget);
      expect(
        find.ancestor(
          of: find.text(r'$ 40.000,00'),
          matching: find.byType(FittedBox),
        ),
        findsOneWidget,
      );

      await settingsProvider.setCurrencySymbol('COP');
      await tester.pumpAndSettle();

      expect(
        find.ancestor(
          of: find.text('COP 40.000,00'),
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
        TextField,
        'Impuestos / IVA (%) (Opcional)',
      );
      final originalField = find.widgetWithText(TextField, 'Precio Original');
      final discountField = find.widgetWithText(
        TextField,
        'Descuento Principal (%)',
      );
      expect(tester.widget<TextField>(taxField).controller!.text, '19');

      await tester.enterText(originalField, '100');
      await tester.enterText(discountField, '10');
      await tester.tap(find.byTooltip('Limpiar todo'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(tester.widget<TextField>(originalField).controller!.text, isEmpty);
      expect(tester.widget<TextField>(discountField).controller!.text, isEmpty);
      expect(tester.widget<TextField>(taxField).controller!.text, '19');
      expect(discountProvider.originalPriceInput, isEmpty);
      expect(discountProvider.finalPrice, isNull);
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
          ChangeNotifierProvider(
            create: (_) => DiscountCalculatorProvider(prefs),
          ),
          ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
        ],
        child: const MaterialApp(home: DiscountCalculatorScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Resumen Financiero'), findsOneWidget);
    final inputsRect = tester.getRect(
      find.widgetWithText(TextField, 'Precio Original'),
    );
    final summaryRect = tester.getRect(find.text('Resumen Financiero'));
    expect(summaryRect.left, greaterThan(inputsRect.right));
  });
}
