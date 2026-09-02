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
}
