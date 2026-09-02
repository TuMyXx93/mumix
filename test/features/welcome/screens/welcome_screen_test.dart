import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numix/features/welcome/screens/welcome_screen.dart';

void main() {
  testWidgets('WelcomeScreen renders app title and icon', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: WelcomeScreen(),
      ),
    );

    expect(find.text('¡Numix!'), findsOneWidget);
    expect(find.byIcon(Icons.calculate), findsOneWidget);

    // Drain the 3-second splash timer
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });
}
