import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/providers/theme_provider.dart';
import 'core/themes/app_theme.dart';
import 'features/calculator/providers/calculator_provider.dart';
import 'features/discount_calculator/providers/discount_provider.dart';
import 'features/home/screens/home_page.dart';
import 'features/sales_price_calculator/providers/sales_price_provider.dart';
import 'features/settings/providers/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SharedPreferences? prefs;
  try {
    prefs = await SharedPreferences.getInstance();
  } catch (_) {
    runApp(const _StartupErrorApp());
    return;
  }

  final initializedPrefs = prefs;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider(initializedPrefs)),
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(initializedPrefs),
        ),
        ChangeNotifierProvider(create: (_) => CalculatorProvider()),
        ChangeNotifierProxyProvider<
          SettingsProvider,
          DiscountCalculatorProvider
        >(
          lazy: false,
          create: (context) => DiscountCalculatorProvider(
            initializedPrefs,
            defaultTax: context.read<SettingsProvider>().defaultTax,
          ),
          update: (_, settings, previous) {
            final provider =
                previous ??
                DiscountCalculatorProvider(
                  initializedPrefs,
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
            initializedPrefs,
            defaultTax: context.read<SettingsProvider>().defaultTax,
          ),
          update: (_, settings, previous) {
            final provider =
                previous ??
                SalesPriceProvider(
                  initializedPrefs,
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
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<ThemeProvider, ThemeMode>(
      selector: (_, provider) => provider.themeMode,
      builder: (context, themeMode, _) {
        return MaterialApp(
          title: 'Numix',
          debugShowCheckedModeBanner: false,
          themeMode: themeMode,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('es', 'CO'), Locale('es')],
          home: const MyHomePage(),
        );
      },
    );
  }
}

class _StartupErrorApp extends StatelessWidget {
  const _StartupErrorApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Numix',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Text(
                'No se pudo inicializar el almacenamiento local de Numix.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
