import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numix/core/widgets/feature_placeholder_scaffold.dart';

void main() {
  testWidgets(
    'renders title, icon, description, custom label and pops safely when root',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: FeaturePlaceholderScaffold(
            title: 'Próximo módulo',
            icon: Icons.construction_rounded,
            description: 'Descripción de prueba.',
            buttonLabel: 'Regresar',
          ),
        ),
      );

      expect(find.text('Próximo módulo'), findsWidgets);
      expect(find.byIcon(Icons.construction_rounded), findsOneWidget);
      expect(find.text('Descripción de prueba.'), findsOneWidget);
      expect(find.text('Regresar'), findsOneWidget);

      await tester.tap(find.text('Regresar'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Descripción de prueba.'), findsOneWidget);
    },
  );

  testWidgets('pops back to previous route when Navigator.canPop is true', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const FeaturePlaceholderScaffold(
                      title: 'En construcción',
                      icon: Icons.info_outline,
                      description: 'Contenido temporal.',
                    ),
                  ),
                );
              },
              child: const Text('Abrir'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Contenido temporal.'), findsOneWidget);

    await tester.tap(find.text('Volver a Inicio'));
    await tester.pumpAndSettle();
    expect(find.text('Abrir'), findsOneWidget);
  });
}
