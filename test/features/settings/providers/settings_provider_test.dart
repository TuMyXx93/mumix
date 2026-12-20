import 'package:flutter_test/flutter_test.dart';
import 'package:numix/features/settings/providers/settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SettingsProvider', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test(
      'loads default values on initialization (19% IVA, \$ es_CO)',
      () async {
        final prefs = await SharedPreferences.getInstance();
        final provider = SettingsProvider(prefs);

        expect(provider.defaultTax, 19.0);
        expect(provider.currencySymbol, r'$');
        expect(provider.formatCurrency(15000), r'$ 15.000,00');
      },
    );

    test('loads valid persisted values cleanly', () async {
      SharedPreferences.setMockInitialValues({
        SettingsProvider.defaultTaxKey: 12.345,
        SettingsProvider.currencySymbolKey: ' EUR ',
      });
      final prefs = await SharedPreferences.getInstance();
      final provider = SettingsProvider(prefs);

      expect(provider.defaultTax, 12.35);
      expect(provider.currencySymbol, 'EUR');
    });

    test('falls back to defaults when persisted values are invalid', () async {
      SharedPreferences.setMockInitialValues({
        SettingsProvider.defaultTaxKey: -10.0,
        SettingsProvider.currencySymbolKey: 'TOOLONG',
      });
      final prefs = await SharedPreferences.getInstance();
      final provider = SettingsProvider(prefs);

      expect(provider.defaultTax, SettingsProvider.defaultTaxRate);
      expect(provider.currencySymbol, SettingsProvider.defaultCurrencySymbol);
    });

    test('persists valid default tax and rejects invalid values', () async {
      final prefs = await SharedPreferences.getInstance();
      final provider = SettingsProvider(prefs);

      expect(await provider.setDefaultTax(16.005), isTrue);
      expect(provider.defaultTax, 16.01);
      expect(prefs.getDouble(SettingsProvider.defaultTaxKey), 16.01);

      expect(await provider.setDefaultTax(-50), isFalse);
      expect(await provider.setDefaultTax(101), isFalse);
      expect(await provider.setDefaultTax(double.nan), isFalse);
      expect(await provider.setDefaultTax(double.infinity), isFalse);
      expect(provider.defaultTax, 16.01);
    });

    test(
      'persists valid currency symbol and rejects empty or >5 chars',
      () async {
        final prefs = await SharedPreferences.getInstance();
        final provider = SettingsProvider(prefs);

        expect(await provider.setCurrencySymbol(' COP '), isTrue);
        expect(provider.currencySymbol, 'COP');
        expect(prefs.getString(SettingsProvider.currencySymbolKey), 'COP');
        expect(provider.formatCurrency(50000), 'COP 50.000,00');

        expect(await provider.setCurrencySymbol('   '), isFalse);
        expect(await provider.setCurrencySymbol('ABCDEF'), isFalse);
        expect(provider.currencySymbol, 'COP');
      },
    );
  });
}
