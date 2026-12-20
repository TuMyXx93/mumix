import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numix/features/home/screens/home_page.dart';
import 'package:numix/features/welcome/screens/welcome_screen.dart';

void main() {
  testWidgets('WelcomeScreen renders Numix and navigates to MyHomePage', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: WelcomeScreen(splashDuration: Duration(milliseconds: 200)),
      ),
    );

    expect(find.text('Numix'), findsOneWidget);
    expect(find.byIcon(Icons.calculate), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    expect(find.byType(MyHomePage), findsOneWidget);
  });

  testWidgets('WelcomeScreen cancels timer cleanly when disposed early', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: WelcomeScreen(splashDuration: Duration(seconds: 2)),
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });
}
