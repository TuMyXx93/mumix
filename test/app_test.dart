import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numix/core/providers/theme_provider.dart';
import 'package:numix/features/calculator/providers/calculator_provider.dart';
import 'package:numix/features/discount_calculator/providers/discount_provider.dart';
import 'package:numix/features/home/screens/home_page.dart';
import 'package:numix/features/sales_price_calculator/providers/sales_price_provider.dart';
import 'package:numix/features/settings/providers/settings_provider.dart';
import 'package:numix/main.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'MyApp configures es_CO localization, switches ThemeMode, and syncs defaultTax',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final themeProvider = ThemeProvider(prefs);
      final settingsProvider = SettingsProvider(prefs);
      final discountProvider = DiscountCalculatorProvider(
        prefs,
        defaultTax: settingsProvider.defaultTax,
      );
      final salesProvider = SalesPriceProvider(
        prefs,
        defaultTax: settingsProvider.defaultTax,
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: themeProvider),
            ChangeNotifierProvider.value(value: settingsProvider),
            ChangeNotifierProvider(create: (_) => CalculatorProvider()),
            ChangeNotifierProxyProvider<
              SettingsProvider,
              DiscountCalculatorProvider
            >(
              lazy: false,
              create: (_) => discountProvider,
              update: (_, settings, previous) {
                final provider = previous ?? discountProvider;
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
              create: (_) => salesProvider,
              update: (_, settings, previous) {
                final provider = previous ?? salesProvider;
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

      expect(find.byType(MyHomePage), findsOneWidget);

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.system);
      expect(app.supportedLocales, const [Locale('es', 'CO'), Locale('es')]);
      expect(discountProvider.taxInput, '19');
      expect(salesProvider.taxInput, '19');

      await themeProvider.setThemeMode(ThemeMode.dark);
      await tester.pumpAndSettle();
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.dark,
      );

      await settingsProvider.setDefaultTax(16);
      await tester.pumpAndSettle();
      expect(discountProvider.taxInput, '16');
      expect(salesProvider.taxInput, '16');
    },
  );
}
