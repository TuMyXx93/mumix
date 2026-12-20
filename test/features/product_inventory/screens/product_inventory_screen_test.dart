import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numix/features/product_inventory/screens/product_inventory_screen.dart';

void main() {
  testWidgets(
    'ProductInventoryScreen renders accented placeholder and pops safely',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: ProductInventoryScreen()),
      );

      expect(find.text('Inventario de Productos'), findsWidgets);
      expect(
        find.text(
          'Módulo en evolución. Muy pronto tendrás gestión completa de stock.',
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
