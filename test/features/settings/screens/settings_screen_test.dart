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

  Widget buildSubject(SharedPreferences prefs) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider(prefs)),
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

  testWidgets('toggles dark mode cleanly via Selector', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(buildSubject(prefs));

    final switchTile = find.byType(SwitchListTile);
    await tester.tap(switchTile);
    await tester.pumpAndSettle();

    expect(tester.widget<SwitchListTile>(switchTile).value, isTrue);
  });
}
