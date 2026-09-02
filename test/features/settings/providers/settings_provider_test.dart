import 'package:flutter_test/flutter_test.dart';
import 'package:numix/features/settings/providers/settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SettingsProvider', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('loads default values on initialization (19% IVA, \$ COP symbol)', () async {
      final prefs = await SharedPreferences.getInstance();
      final provider = SettingsProvider(prefs);

      expect(provider.defaultTax, 19.0);
      expect(provider.currencySymbol, r'$');
      expect(provider.formatCurrency(15000), contains('15'));
    });

    test('persists and updates default tax', () async {
      final prefs = await SharedPreferences.getInstance();
      final provider = SettingsProvider(prefs);

      await provider.setDefaultTax(16.0);
      expect(provider.defaultTax, 16.0);
      expect(prefs.getDouble('settings_default_tax'), 16.0);
    });

    test('persists and updates currency symbol', () async {
      final prefs = await SharedPreferences.getInstance();
      final provider = SettingsProvider(prefs);

      await provider.setCurrencySymbol('COP');
      expect(provider.currencySymbol, 'COP');
      expect(prefs.getString('settings_currency_symbol'), 'COP');
      expect(provider.formatCurrency(50000), contains('COP'));
    });
  });
}
