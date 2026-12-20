import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numix/features/calculator/providers/calculator_provider.dart';
import 'package:numix/features/calculator/screens/calculator_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets(
    'CalculatorScreen renders title, buttons, semantics and performs calculation',
    (tester) async {
      final semanticsHandle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => CalculatorProvider(),
            child: const MaterialApp(home: CalculatorScreen()),
          ),
        );

        expect(find.text('Calculadora'), findsOneWidget);
        expect(find.bySemanticsLabel('Limpiar todo'), findsOneWidget);
        expect(find.bySemanticsLabel('Borrar último carácter'), findsOneWidget);
        expect(find.bySemanticsLabel('Porcentaje'), findsOneWidget);
        expect(find.bySemanticsLabel('Dividir'), findsOneWidget);
        expect(find.bySemanticsLabel('Multiplicar'), findsOneWidget);
        expect(find.bySemanticsLabel('Restar'), findsOneWidget);
        expect(find.bySemanticsLabel('Sumar'), findsOneWidget);
        expect(find.bySemanticsLabel('Igual'), findsOneWidget);

        await tester.tap(find.text('7'));
        await tester.pump();
        await tester.tap(find.text('+'));
        await tester.pump();
        await tester.tap(find.text('5'));
        await tester.pump();

        expect(find.text('12'), findsOneWidget);

        await tester.tap(find.text('='));
        await tester.pump();

        expect(find.text('12'), findsWidgets);
      } finally {
        semanticsHandle.dispose();
      }
    },
  );

  testWidgets(
    'CalculatorScreen keeps bottom keypad row above 3-button nav bar',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => CalculatorProvider(),
          child: const MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(
                size: Size(360, 800),
                padding: EdgeInsets.only(bottom: 48),
              ),
              child: CalculatorScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final equalsButtonRect = tester.getRect(
        find.ancestor(of: find.text('='), matching: find.byType(InkWell)).first,
      );
      final equalsTextRect = tester.getRect(find.text('='));

      expect(equalsButtonRect.bottom, lessThanOrEqualTo(800 - 48));
      expect(equalsTextRect.bottom, lessThanOrEqualTo(800 - 48));
    },
  );

  testWidgets(
    'CalculatorScreen renders compact landscape 2-panel layout respecting side and bottom insets',
    (tester) async {
      tester.view.physicalSize = const Size(800, 360);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => CalculatorProvider(),
          child: const MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(
                size: Size(800, 360),
                padding: EdgeInsets.only(right: 48, bottom: 16),
              ),
              child: CalculatorScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(VerticalDivider), findsOneWidget);

      final equalsButtonRect = tester.getRect(
        find.ancestor(of: find.text('='), matching: find.byType(InkWell)).first,
      );
      final zeroButtonRect = tester.getRect(
        find.ancestor(of: find.text('0'), matching: find.byType(InkWell)).first,
      );

      expect(equalsButtonRect.right, lessThanOrEqualTo(800 - 48));
      expect(equalsButtonRect.bottom, lessThanOrEqualTo(360 - 16));
      expect(equalsButtonRect.height, greaterThanOrEqualTo(48));
      expect(zeroButtonRect.height, greaterThanOrEqualTo(48));
    },
  );
}
