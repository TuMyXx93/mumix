import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/utils/currency_formatter.dart';

class SettingsProvider extends ChangeNotifier {
  static const _defaultTaxKey = 'settings_default_tax';
  static const _currencySymbolKey = 'settings_currency_symbol';

  final SharedPreferences _prefs;

  double _defaultTax = 19.0;
  String _currencySymbol = r'$';

  SettingsProvider(this._prefs) {
    _loadFromPrefs();
  }

  double get defaultTax => _defaultTax;
  String get currencySymbol => _currencySymbol;

  void _loadFromPrefs() {
    _defaultTax = _prefs.getDouble(_defaultTaxKey) ?? 19.0;
    _currencySymbol = _prefs.getString(_currencySymbolKey) ?? r'$';
  }

  Future<void> setDefaultTax(double tax) async {
    _defaultTax = tax;
    await _prefs.setDouble(_defaultTaxKey, tax);
    notifyListeners();
  }

  Future<void> setCurrencySymbol(String symbol) async {
    _currencySymbol = symbol;
    await _prefs.setString(_currencySymbolKey, symbol);
    notifyListeners();
  }

  /// Formats currency using the cached formatter to avoid jank on low-end hardware.
  String formatCurrency(double value, {int decimalDigits = 2}) {
    return CurrencyFormatter.format(
      value,
      symbol: _currencySymbol,
      decimalDigits: decimalDigits,
    );
  }
}
