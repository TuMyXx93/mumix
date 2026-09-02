import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numix/features/product_inventory/screens/product_inventory_screen.dart';

void main() {
  testWidgets('ProductInventoryScreen renders placeholder title and message', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ProductInventoryScreen(),
      ),
    );

    expect(find.text('Inventario de Productos'), findsWidgets);
    expect(find.text('Modulo en evolucion. Muy pronto tendras gestion completa de stock.'), findsOneWidget);
    expect(find.text('Volver a Inicio'), findsOneWidget);
  });
}
