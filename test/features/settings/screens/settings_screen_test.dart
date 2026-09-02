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

  testWidgets('SettingsScreen renders inputs and saves preferences', (tester) async {
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider(prefs)),
          ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
        ],
        child: const MaterialApp(
          home: SettingsScreen(),
        ),
      ),
    );

    expect(find.text('Configuración'), findsOneWidget);
    expect(find.text('Preferencias Globales'), findsOneWidget);
    expect(find.text('Modo Oscuro'), findsOneWidget);
    expect(find.text('Guardar Preferencias'), findsOneWidget);

    await tester.tap(find.text('Guardar Preferencias'));
    await tester.pumpAndSettle();

    expect(find.text('Configuración guardada'), findsOneWidget);
  });
}
