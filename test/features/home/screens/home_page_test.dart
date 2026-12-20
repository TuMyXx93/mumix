import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numix/core/providers/theme_provider.dart';
import 'package:numix/features/calculator/providers/calculator_provider.dart';
import 'package:numix/features/calculator/screens/calculator_screen.dart';
import 'package:numix/features/discount_calculator/providers/discount_provider.dart';
import 'package:numix/features/discount_calculator/screens/discount_calculator_screen.dart';
import 'package:numix/features/home/screens/home_page.dart';
import 'package:numix/features/product_inventory/screens/product_inventory_screen.dart';
import 'package:numix/features/sales_history/screens/sales_history_screen.dart';
import 'package:numix/features/sales_price_calculator/providers/sales_price_provider.dart';
import 'package:numix/features/sales_price_calculator/screens/sales_price_calculator_screen.dart';
import 'package:numix/features/settings/providers/settings_provider.dart';
import 'package:numix/features/settings/screens/settings_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpHome(
    WidgetTester tester,
    SharedPreferences prefs, {
    Size? logicalSize,
    double textScaleFactor = 1.0,
    bool? enableBetaModules,
  }) async {
    if (logicalSize != null) {
      tester.view.physicalSize = logicalSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider(prefs)),
          ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
          ChangeNotifierProvider(create: (_) => CalculatorProvider()),
          ChangeNotifierProvider(
            create: (_) => DiscountCalculatorProvider(prefs),
          ),
          ChangeNotifierProvider(create: (_) => SalesPriceProvider(prefs)),
        ],
        child: MaterialApp(
          builder: (context, child) {
            final mediaQuery = MediaQuery.of(context);
            return MediaQuery(
              data: mediaQuery.copyWith(
                textScaler: TextScaler.linear(textScaleFactor),
              ),
              child: child!,
            );
          },
          home: enableBetaModules == null
              ? const MyHomePage()
              : MyHomePage(enableBetaModules: enableBetaModules),
        ),
      ),
    );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'home shows unified title, accented copy, tooltip and main tools',
    (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await pumpHome(tester, prefs);

      expect(find.text('Numix'), findsOneWidget);
      expect(find.text('Panel principal'), findsOneWidget);
      expect(
        find.text('Accede rápido a tus herramientas comerciales.'),
        findsOneWidget,
      );
      expect(find.byTooltip('Configuración'), findsOneWidget);
      expect(find.text('Calculadora Estándar'), findsOneWidget);
      expect(find.text('Calculadora de Descuentos'), findsOneWidget);
      expect(find.text('Calculadora de Precios'), findsOneWidget);
      expect(find.text('Inventario de Productos'), findsNothing);
      expect(find.text('Historial de Ventas'), findsNothing);
    },
  );

  testWidgets(
    'home shows beta placeholder modules when enableBetaModules is true',
    (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await pumpHome(tester, prefs, enableBetaModules: true);

      expect(find.byType(Card), findsNWidgets(5));
      expect(find.text('Inventario de Productos'), findsOneWidget);
      expect(find.text('Historial de Ventas'), findsOneWidget);
    },
  );

  testWidgets('home navigates to discount calculator screen', (tester) async {
    final prefs = await SharedPreferences.getInstance();

    await pumpHome(tester, prefs);

    await tester.tap(find.text('Calculadora de Descuentos'));
    await tester.pumpAndSettle();

    expect(find.byType(DiscountCalculatorScreen), findsOneWidget);
  });

  testWidgets('home navigates to all active destinations', (tester) async {
    final prefs = await SharedPreferences.getInstance();

    await pumpHome(tester, prefs);

    await tester.tap(find.text('Calculadora Estándar'));
    await tester.pumpAndSettle();
    expect(find.byType(CalculatorScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Calculadora de Precios'));
    await tester.pumpAndSettle();
    expect(find.byType(SalesPriceCalculatorScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Configuración'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('home navigates to beta modules when enableBetaModules is true', (
    tester,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await pumpHome(tester, prefs, enableBetaModules: true);

    await tester.scrollUntilVisible(find.text('Inventario de Productos'), 200);
    await tester.tap(find.text('Inventario de Productos'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductInventoryScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Historial de Ventas'), 200);
    await tester.tap(find.text('Historial de Ventas'));
    await tester.pumpAndSettle();
    expect(find.byType(SalesHistoryScreen), findsOneWidget);
  });

  testWidgets('home keeps compact dashboard card height baseline', (
    tester,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await pumpHome(tester, prefs);

    expect(find.byType(Card), findsNWidgets(3));
    final firstCardSize = tester.getSize(find.byType(Card).first);
    expect(firstCardSize.height, closeTo(124, 0.1));
  });

  testWidgets('home uses 2 columns at tablet width (800x600)', (tester) async {
    final prefs = await SharedPreferences.getInstance();

    await pumpHome(tester, prefs, logicalSize: const Size(800, 600));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final firstRect = tester.getRect(find.byType(Card).at(0));
    final secondRect = tester.getRect(find.byType(Card).at(1));
    expect(secondRect.top, closeTo(firstRect.top, 0.1));
    expect(secondRect.left, greaterThan(firstRect.right));
  });

  testWidgets('home scales card height cleanly at 2.0x text without overflow', (
    tester,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await pumpHome(
      tester,
      prefs,
      logicalSize: const Size(800, 600),
      textScaleFactor: 2.0,
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final firstCardSize = tester.getSize(find.byType(Card).first);
    expect(firstCardSize.height, greaterThan(180));
  });
}
