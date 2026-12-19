import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numix/features/sales_history/screens/sales_history_screen.dart';

void main() {
  testWidgets('SalesHistoryScreen renders placeholder title and message', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SalesHistoryScreen(),
      ),
    );

    expect(find.text('Historial de Ventas'), findsWidgets);
    expect(find.text('Modulo en evolucion. Aqui veras trazabilidad y metricas de ventas.'), findsOneWidget);
    expect(find.text('Volver a Inicio'), findsOneWidget);
  });
}
