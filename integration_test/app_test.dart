import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:numix/core/providers/theme_provider.dart';
import 'package:numix/features/calculator/providers/calculator_provider.dart';
import 'package:numix/features/discount_calculator/providers/discount_provider.dart';
import 'package:numix/features/sales_price_calculator/providers/sales_price_provider.dart';
import 'package:numix/features/settings/providers/settings_provider.dart';
import 'package:numix/main.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('E2E smoke flow: home -> discount calculator -> settings', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider(prefs)),
          ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
          ChangeNotifierProvider(create: (_) => CalculatorProvider()),
          ChangeNotifierProxyProvider<
            SettingsProvider,
            DiscountCalculatorProvider
          >(
            lazy: false,
            create: (context) => DiscountCalculatorProvider(
              prefs,
              defaultTax: context.read<SettingsProvider>().defaultTax,
            ),
            update: (_, settings, previous) {
              final provider =
                  previous ??
                  DiscountCalculatorProvider(
                    prefs,
                    defaultTax: settings.defaultTax,
                  );
              final latestTax = settings.defaultTax;
              if (provider.defaultTax != latestTax) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  provider.updateDefaultTax(latestTax);
                });
              }
              return provider;
            },
          ),
          ChangeNotifierProxyProvider<SettingsProvider, SalesPriceProvider>(
            lazy: false,
            create: (context) => SalesPriceProvider(
              prefs,
              defaultTax: context.read<SettingsProvider>().defaultTax,
            ),
            update: (_, settings, previous) {
              final provider =
                  previous ??
                  SalesPriceProvider(prefs, defaultTax: settings.defaultTax);
              final latestTax = settings.defaultTax;
              if (provider.defaultTax != latestTax) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  provider.updateDefaultTax(latestTax);
                });
              }
              return provider;
            },
          ),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Numix'), findsOneWidget);

    await tester.tap(find.text('Calculadora de Descuentos'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Precio Original'),
      r'$ 50.000',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Descuento Principal (%)'),
      '20',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Impuestos / IVA (%) (Opcional)'),
      '',
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('Precio Final a Pagar'), findsOneWidget);
    expect(find.text(r'$ 40.000,00'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Configuración'));
    await tester.pumpAndSettle();

    expect(find.text('Preferencias Globales'), findsOneWidget);
  });
}
