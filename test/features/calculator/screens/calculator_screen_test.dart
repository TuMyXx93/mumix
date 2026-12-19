import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numix/features/calculator/providers/calculator_provider.dart';
import 'package:numix/features/calculator/screens/calculator_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('CalculatorScreen renders title, buttons and performs calculation', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => CalculatorProvider(),
        child: const MaterialApp(
          home: CalculatorScreen(),
        ),
      ),
    );

    expect(find.text('Calculadora'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
    expect(find.text('⌫'), findsOneWidget);
    expect(find.text('='), findsOneWidget);

    // Tap 7, +, 5, =
    await tester.tap(find.text('7'));
    await tester.pump();
    await tester.tap(find.text('+'));
    await tester.pump();
    await tester.tap(find.text('5'));
    await tester.pump();

    // Preview should show 12
    expect(find.text('12'), findsOneWidget);

    await tester.tap(find.text('='));
    await tester.pump();

    expect(find.text('12'), findsWidgets);
  });

  testWidgets('CalculatorScreen keeps bottom keypad row above 3-button nav bar',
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
  });
}
