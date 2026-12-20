import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/utils/exact_decimal.dart';
import '../../../core/utils/number_sanitizer.dart';

enum MarginType { markup, margin }

class SalesPriceProvider extends ChangeNotifier {
  static const String costKey = 'sales_cost';
  static const String profitPercentKey = 'sales_profit';
  static const String taxKey = 'sales_tax';
  static const String marginTypeKey = 'sales_margin_type';

  final SharedPreferences _prefs;

  double? _baseSalePrice;
  double? _finalPrice;
  double? _profitAmount;
  double? _taxAmount;
  String? _errorMessage;

  MarginType _marginType = MarginType.markup;

  // Persisted inputs
  String _costInput = '';
  String _profitPercentInput = '';
  String _taxInput = '';
  double _defaultTax = 0.0;
  bool _hasUserTaxDraft = false;

  SalesPriceProvider(this._prefs, {double defaultTax = 0.0}) {
    _defaultTax = _sanitizeDefaultTax(defaultTax);
    _loadFromPrefs();
  }

  // Getters
  double? get baseSalePrice => _baseSalePrice;
  double? get finalPrice => _finalPrice;
  double? get profitAmount => _profitAmount;
  double? get taxAmount => _taxAmount;
  String? get errorMessage => _errorMessage;
  MarginType get marginType => _marginType;

  String get costInput => _costInput;
  String get profitPercentInput => _profitPercentInput;
  String get taxInput => _taxInput;
  double get defaultTax => _defaultTax;

  static double _sanitizeDefaultTax(double value) {
    if (!value.isFinite || value < 0 || value > 100) return 0.0;
    return NumberSanitizer.roundCommercial(value, decimals: 2);
  }

  static String _formatDefaultTax(double value) {
    if (value <= 0) return '';
    final exact = ExactDecimal.fromDouble(value);
    if (exact == null || exact.isZero) return '';
    return exact.toCanonicalString(stripTrailingZeros: true);
  }

  void _loadFromPrefs() {
    _costInput = _prefs.getString(costKey) ?? '';
    _profitPercentInput = _prefs.getString(profitPercentKey) ?? '';

    if (_prefs.containsKey(taxKey)) {
      _hasUserTaxDraft = true;
      _taxInput = _prefs.getString(taxKey) ?? '';
    } else {
      _hasUserTaxDraft = false;
      _taxInput = _formatDefaultTax(_defaultTax);
    }

    final typeIndex = _prefs.getInt(marginTypeKey) ?? 0;
    _marginType = typeIndex == 0 ? MarginType.markup : MarginType.margin;

    if (_costInput.trim().isNotEmpty && _profitPercentInput.trim().isNotEmpty) {
      _calculateInternal(notify: false);
    }
  }

  /// Synchronizes the fallback tax rate from Settings without overriding a
  /// user-entered or previously persisted tax draft.
  void updateDefaultTax(double defaultTax) {
    final sanitized = _sanitizeDefaultTax(defaultTax);
    if (sanitized == _defaultTax) return;
    _defaultTax = sanitized;
    if (!_hasUserTaxDraft) {
      _taxInput = _formatDefaultTax(_defaultTax);
      _calculateInternal(notify: true);
    }
  }

  void setMarginType(MarginType type) {
    _marginType = type;
    _prefs.setInt(marginTypeKey, type == MarginType.markup ? 0 : 1);
    _calculateInternal(notify: true);
  }

  void calculatePrice({
    required String costStr,
    required String profitPercentStr,
    String taxStr = '',
  }) {
    _costInput = costStr;
    _profitPercentInput = profitPercentStr;
    _taxInput = taxStr;
    _hasUserTaxDraft = true;

    _prefs.setString(costKey, costStr);
    _prefs.setString(profitPercentKey, profitPercentStr);
    _prefs.setString(taxKey, taxStr);

    _calculateInternal(notify: true);
  }

  void _calculateInternal({required bool notify}) {
    _errorMessage = null;

    if (_costInput.trim().isEmpty || _profitPercentInput.trim().isEmpty) {
      _clearResults();
      if (notify) notifyListeners();
      return;
    }

    final costExact = NumberSanitizer.tryParseExact(_costInput);
    final profitPercentExact = NumberSanitizer.tryParseExact(
      _profitPercentInput,
    );
    final taxPercentExact = _taxInput.trim().isEmpty
        ? ExactDecimal.zero
        : NumberSanitizer.tryParseExact(_taxInput);

    if (costExact == null ||
        profitPercentExact == null ||
        taxPercentExact == null) {
      _errorMessage = 'Valores numéricos inválidos';
      _clearResults();
      if (notify) notifyListeners();
      return;
    }

    if (costExact.isNegative ||
        profitPercentExact.isNegative ||
        taxPercentExact.isNegative) {
      _errorMessage = 'Los valores no pueden ser negativos';
      _clearResults();
      if (notify) notifyListeners();
      return;
    }

    if (!NumberSanitizer.isWithinCommercialLimit(costExact) ||
        !NumberSanitizer.isWithinCommercialLimit(profitPercentExact) ||
        !NumberSanitizer.isWithinCommercialLimit(taxPercentExact)) {
      _errorMessage = 'El valor excede el límite comercial permitido';
      _clearResults();
      if (notify) notifyListeners();
      return;
    }

    final costRounded = costExact.roundHalfUp(2);
    late final ExactDecimal baseSaleExact;
    late final ExactDecimal profitExact;

    if (_marginType == MarginType.markup) {
      profitExact = (costExact * profitPercentExact.divideByPowerOfTen(2))
          .roundHalfUp(2);
      baseSaleExact = costRounded + profitExact;
    } else {
      if (profitPercentExact.compareTo(ExactDecimal.hundred) >= 0) {
        _errorMessage = 'El margen sobre venta debe ser menor a 100%';
        _clearResults();
        if (notify) notifyListeners();
        return;
      }

      final denominator =
          ExactDecimal.one - profitPercentExact.divideByPowerOfTen(2);
      baseSaleExact = costExact.divideAndRound(denominator, decimals: 2);
      profitExact = baseSaleExact - costRounded;
    }

    final taxAmountExact =
        (baseSaleExact * taxPercentExact.divideByPowerOfTen(2)).roundHalfUp(2);
    final finalExact = baseSaleExact + taxAmountExact;

    if (!NumberSanitizer.isWithinCommercialLimit(baseSaleExact) ||
        !NumberSanitizer.isWithinCommercialLimit(profitExact) ||
        !NumberSanitizer.isWithinCommercialLimit(taxAmountExact) ||
        !NumberSanitizer.isWithinCommercialLimit(finalExact)) {
      _errorMessage = 'El valor excede el límite comercial permitido';
      _clearResults();
      if (notify) notifyListeners();
      return;
    }

    _baseSalePrice = baseSaleExact.toDouble();
    _profitAmount = profitExact.toDouble();
    _taxAmount = taxAmountExact.toDouble();
    _finalPrice = finalExact.toDouble();

    if (notify) notifyListeners();
  }

  void _clearResults() {
    _baseSalePrice = null;
    _finalPrice = null;
    _profitAmount = null;
    _taxAmount = null;
  }

  void clear() {
    _costInput = '';
    _profitPercentInput = '';
    _hasUserTaxDraft = false;
    _taxInput = _formatDefaultTax(_defaultTax);

    _prefs.remove(costKey);
    _prefs.remove(profitPercentKey);
    _prefs.remove(taxKey);

    _clearResults();
    _errorMessage = null;
    notifyListeners();
  }
}
