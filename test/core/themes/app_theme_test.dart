import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numix/core/themes/app_theme.dart';

void main() {
  test('AppTheme exposes brand constants and cached M3 themes', () {
    expect(AppTheme.seedColor, const Color(0xFF0E7490));
    expect(AppTheme.brandBackground, const Color(0xFF083344));
    expect(AppTheme.brandAccent, const Color(0xFF22D3EE));

    final light = AppTheme.lightTheme;
    final dark = AppTheme.darkTheme;

    expect(identical(light, AppTheme.lightTheme), isTrue);
    expect(identical(dark, AppTheme.darkTheme), isTrue);
    expect(light.useMaterial3, isTrue);
    expect(dark.useMaterial3, isTrue);
    expect(light.brightness, Brightness.light);
    expect(dark.brightness, Brightness.dark);
  });

  test(
    'AppTheme configures flat AppBar, subtle bordered Card, buttons and inputs',
    () {
      final light = AppTheme.lightTheme;
      final dark = AppTheme.darkTheme;

      for (final theme in [light, dark]) {
        expect(theme.appBarTheme.backgroundColor, theme.colorScheme.surface);
        expect(theme.appBarTheme.elevation, 0);
        expect(theme.appBarTheme.scrolledUnderElevation, 0);
        expect(theme.appBarTheme.surfaceTintColor, Colors.transparent);

        expect(theme.cardTheme.elevation, 0);
        expect(theme.cardTheme.shape, isA<RoundedRectangleBorder>());
        final cardShape = theme.cardTheme.shape! as RoundedRectangleBorder;
        expect(cardShape.side.width, greaterThan(0));

        expect(theme.elevatedButtonTheme.style, isNotNull);
        expect(theme.filledButtonTheme.style, isNotNull);

        expect(theme.inputDecorationTheme.filled, isTrue);
        expect(theme.inputDecorationTheme.enabledBorder, isNotNull);
        expect(theme.inputDecorationTheme.focusedBorder, isNotNull);
        expect(theme.inputDecorationTheme.errorBorder, isNotNull);
        expect(theme.inputDecorationTheme.focusedErrorBorder, isNotNull);
      }

      expect(light.cardTheme.color, light.colorScheme.surfaceContainerLowest);
      expect(dark.cardTheme.color, dark.colorScheme.surfaceContainerLow);
      expect(
        light.inputDecorationTheme.fillColor,
        light.colorScheme.surfaceContainerLow,
      );
      expect(
        dark.inputDecorationTheme.fillColor,
        dark.colorScheme.surfaceContainerHigh,
      );
    },
  );
}
