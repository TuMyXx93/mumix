import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/number_sanitizer.dart';

class SettingsProvider extends ChangeNotifier {
  static const String defaultTaxKey = 'settings_default_tax';
  static const String currencySymbolKey = 'settings_currency_symbol';
  static const double defaultTaxRate = 19.0;
  static const String defaultCurrencySymbol = r'$';
  static const double minTaxRate = 0.0;
  static const double maxTaxRate = 100.0;
  static const int maxCurrencySymbolLength = 5;

  final SharedPreferences _prefs;

  double _defaultTax = defaultTaxRate;
  String _currencySymbol = defaultCurrencySymbol;

  SettingsProvider(this._prefs) {
    _loadFromPrefs();
  }

  double get defaultTax => _defaultTax;
  String get currencySymbol => _currencySymbol;

  void _loadFromPrefs() {
    final storedTax = _prefs.getDouble(defaultTaxKey);
    if (storedTax != null &&
        storedTax.isFinite &&
        storedTax >= minTaxRate &&
        storedTax <= maxTaxRate) {
      _defaultTax = NumberSanitizer.roundCommercial(storedTax, decimals: 2);
    } else {
      _defaultTax = defaultTaxRate;
    }

    final storedSymbol = _prefs.getString(currencySymbolKey)?.trim();
    if (storedSymbol != null &&
        storedSymbol.isNotEmpty &&
        storedSymbol.length <= maxCurrencySymbolLength) {
      _currencySymbol = storedSymbol;
    } else {
      _currencySymbol = defaultCurrencySymbol;
    }
  }

  Future<bool> setDefaultTax(double tax) async {
    if (!tax.isFinite || tax < minTaxRate || tax > maxTaxRate) {
      return false;
    }
    final rounded = NumberSanitizer.roundCommercial(tax, decimals: 2);
    _defaultTax = rounded;
    await _prefs.setDouble(defaultTaxKey, rounded);
    notifyListeners();
    return true;
  }

  Future<bool> setCurrencySymbol(String symbol) async {
    final trimmed = symbol.trim();
    if (trimmed.isEmpty || trimmed.length > maxCurrencySymbolLength) {
      return false;
    }
    _currencySymbol = trimmed;
    await _prefs.setString(currencySymbolKey, trimmed);
    notifyListeners();
    return true;
  }

  /// Formats currency using the cached `es_CO` formatter to avoid jank on
  /// low-end hardware.
  String formatCurrency(double value, {int decimalDigits = 2}) {
    return CurrencyFormatter.format(
      value,
      symbol: _currencySymbol,
      decimalDigits: decimalDigits,
      locale: CurrencyFormatter.defaultLocale,
    );
  }
}
