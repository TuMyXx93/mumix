import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numix/features/sales_history/screens/sales_history_screen.dart';

void main() {
  testWidgets(
    'SalesHistoryScreen renders accented placeholder and pops safely',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SalesHistoryScreen()));

      expect(find.text('Historial de Ventas'), findsWidgets);
      expect(
        find.text(
          'Módulo en evolución. Aquí verás trazabilidad y métricas de ventas.',
        ),
        findsOneWidget,
      );
      expect(find.text('Volver a Inicio'), findsOneWidget);

      await tester.tap(find.text('Volver a Inicio'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}
