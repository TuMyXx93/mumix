import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numix/core/providers/theme_provider.dart';
import 'package:numix/features/settings/providers/settings_provider.dart';
import 'package:numix/features/settings/screens/settings_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget buildSubject(SharedPreferences prefs, {ThemeProvider? themeProvider}) {
    return MultiProvider(
      providers: [
        themeProvider == null
            ? ChangeNotifierProvider(create: (_) => ThemeProvider(prefs))
            : ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
      ],
      child: const MaterialApp(home: SettingsScreen()),
    );
  }

  testWidgets('saves comma decimal tax (19,5) and persists settings', (
    tester,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(buildSubject(prefs));

    final taxField = find.widgetWithText(TextField, 'Impuesto por defecto (%)');
    final currencyField = find.widgetWithText(TextField, 'Símbolo de Moneda');

    await tester.enterText(taxField, '19,5');
    await tester.enterText(currencyField, 'COP');
    await tester.tap(find.text('Guardar Preferencias'));
    await tester.pumpAndSettle();

    expect(find.text('Configuración guardada'), findsOneWidget);
    expect(prefs.getDouble(SettingsProvider.defaultTaxKey), 19.5);
    expect(prefs.getString(SettingsProvider.currencySymbolKey), 'COP');
  });

  testWidgets(
    'rejects out-of-range tax and empty symbol without fake SnackBar',
    (tester) async {
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(buildSubject(prefs));

      final taxField = find.widgetWithText(
        TextField,
        'Impuesto por defecto (%)',
      );
      final currencyField = find.widgetWithText(TextField, 'Símbolo de Moneda');

      await tester.enterText(taxField, '150');
      await tester.enterText(currencyField, '   ');
      await tester.tap(find.text('Guardar Preferencias'));
      await tester.pumpAndSettle();

      expect(
        find.text('El impuesto debe estar entre 0% y 100%'),
        findsOneWidget,
      );
      expect(
        find.text('El símbolo de moneda no puede estar vacío'),
        findsOneWidget,
      );
      expect(find.text('Configuración guardada'), findsNothing);
      expect(prefs.getDouble(SettingsProvider.defaultTaxKey), isNull);
      expect(prefs.getString(SettingsProvider.currencySymbolKey), isNull);
    },
  );

  testWidgets('rejects cleared tax when negative/NaN input is blocked', (
    tester,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(buildSubject(prefs));

    final taxField = find.widgetWithText(TextField, 'Impuesto por defecto (%)');
    await tester.enterText(taxField, '');
    await tester.enterText(taxField, '-50');
    await tester.tap(find.text('Guardar Preferencias'));
    await tester.pumpAndSettle();

    expect(
      find.text('Ingrese un porcentaje de impuesto válido'),
      findsOneWidget,
    );
    expect(find.text('Configuración guardada'), findsNothing);
  });

  testWidgets('switches ThemeMode via SegmentedButton on narrow phone width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final prefs = await SharedPreferences.getInstance();
    final themeProvider = ThemeProvider(prefs);
    await tester.pumpWidget(buildSubject(prefs, themeProvider: themeProvider));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(themeProvider.themeMode, ThemeMode.system);

    final sistemaText = tester.widget<Text>(find.text('Sistema'));
    expect(sistemaText.maxLines, 1);
    expect(sistemaText.softWrap, isFalse);
    expect(
      find.ancestor(of: find.text('Sistema'), matching: find.byType(FittedBox)),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.brightness_auto_rounded), findsNothing);

    await tester.tap(find.text('Oscuro'));
    await tester.pumpAndSettle();
    expect(themeProvider.themeMode, ThemeMode.dark);
    expect(prefs.getString(ThemeProvider.themeModeKey), 'dark');

    await tester.tap(find.text('Claro'));
    await tester.pumpAndSettle();
    expect(themeProvider.themeMode, ThemeMode.light);
    expect(prefs.getString(ThemeProvider.themeModeKey), 'light');

    await tester.tap(find.text('Sistema'));
    await tester.pumpAndSettle();
    expect(themeProvider.themeMode, ThemeMode.system);
    expect(prefs.getString(ThemeProvider.themeModeKey), 'system');
  });

  testWidgets(
    'keeps Sistema label on a single line at 360x800 with 2.0x text scale',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ThemeProvider(prefs)),
            ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
          ],
          child: MaterialApp(
            builder: (context, child) {
              final mediaQuery = MediaQuery.of(context);
              return MediaQuery(
                data: mediaQuery.copyWith(
                  textScaler: const TextScaler.linear(2.0),
                ),
                child: child!,
              );
            },
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.brightness_auto_rounded), findsNothing);
      final sistemaFinder = find.text('Sistema');
      final sistemaText = tester.widget<Text>(sistemaFinder);
      expect(sistemaText.maxLines, 1);
      expect(sistemaText.softWrap, isFalse);
      expect(
        find.ancestor(of: sistemaFinder, matching: find.byType(FittedBox)),
        findsOneWidget,
      );
      final sistemaRect = tester.getRect(sistemaFinder);
      final claroRect = tester.getRect(find.text('Claro'));
      expect(sistemaRect.center.dy, closeTo(claroRect.center.dy, 1.0));
      expect(sistemaRect.height, lessThanOrEqualTo(claroRect.height + 1.0));
    },
  );
}
