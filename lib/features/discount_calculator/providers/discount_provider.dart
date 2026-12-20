import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/utils/exact_decimal.dart';
import '../../../core/utils/number_sanitizer.dart';

enum DiscountType { percentage, fixedAmount }

class DiscountCalculatorProvider extends ChangeNotifier {
  static const String originalPriceKey = 'disc_orig';
  static const String primaryDiscountKey = 'disc_pri';
  static const String additionalDiscountKey = 'disc_add';
  static const String taxKey = 'disc_tax';
  static const String discountTypeKey = 'disc_type';

  final SharedPreferences _prefs;

  double? _subtotal;
  double? _finalPrice;
  double? _savedAmount;
  double? _taxAmount;
  String? _errorMessage;

  DiscountType _discountType = DiscountType.percentage;

  // Persisted inputs
  String _originalPriceInput = '';
  String _primaryDiscountInput = '';
  String _additionalDiscountInput = '';
  String _taxInput = '';
  double _defaultTax = 0.0;
  bool _hasUserTaxDraft = false;

  // Parsed original price for UI
  double? _originalPrice;

  DiscountCalculatorProvider(this._prefs, {double defaultTax = 0.0}) {
    _defaultTax = _sanitizeDefaultTax(defaultTax);
    _loadFromPrefs();
  }

  // Getters
  double? get subtotal => _subtotal;
  double? get finalPrice => _finalPrice;
  double? get savedAmount => _savedAmount;
  double? get taxAmount => _taxAmount;
  String? get errorMessage => _errorMessage;
  DiscountType get discountType => _discountType;

  String get originalPriceInput => _originalPriceInput;
  String get primaryDiscountInput => _primaryDiscountInput;
  String get additionalDiscountInput => _additionalDiscountInput;
  String get taxInput => _taxInput;
  double get defaultTax => _defaultTax;
  double? get originalPrice => _originalPrice;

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
    _originalPriceInput = _prefs.getString(originalPriceKey) ?? '';
    _primaryDiscountInput = _prefs.getString(primaryDiscountKey) ?? '';
    _additionalDiscountInput = _prefs.getString(additionalDiscountKey) ?? '';

    if (_prefs.containsKey(taxKey)) {
      _hasUserTaxDraft = true;
      _taxInput = _prefs.getString(taxKey) ?? '';
    } else {
      _hasUserTaxDraft = false;
      _taxInput = _formatDefaultTax(_defaultTax);
    }

    final typeIndex = _prefs.getInt(discountTypeKey) ?? 0;
    _discountType = typeIndex == 0
        ? DiscountType.percentage
        : DiscountType.fixedAmount;

    if (_originalPriceInput.trim().isNotEmpty &&
        _primaryDiscountInput.trim().isNotEmpty) {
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

  void setDiscountType(DiscountType type) {
    _discountType = type;
    _prefs.setInt(discountTypeKey, type == DiscountType.percentage ? 0 : 1);
    _calculateInternal(notify: true);
  }

  void calculateDiscount({
    required String originalPriceStr,
    required String primaryDiscountStr,
    String additionalDiscountStr = '',
    String taxStr = '',
  }) {
    _originalPriceInput = originalPriceStr;
    _primaryDiscountInput = primaryDiscountStr;
    _additionalDiscountInput = additionalDiscountStr;
    _taxInput = taxStr;
    _hasUserTaxDraft = true;

    _prefs.setString(originalPriceKey, originalPriceStr);
    _prefs.setString(primaryDiscountKey, primaryDiscountStr);
    _prefs.setString(additionalDiscountKey, additionalDiscountStr);
    _prefs.setString(taxKey, taxStr);

    _calculateInternal(notify: true);
  }

  void _calculateInternal({required bool notify}) {
    _errorMessage = null;

    if (_originalPriceInput.trim().isEmpty ||
        _primaryDiscountInput.trim().isEmpty) {
      _clearResults();
      if (notify) notifyListeners();
      return;
    }

    final origExact = NumberSanitizer.tryParseExact(_originalPriceInput);
    final primaryExact = NumberSanitizer.tryParseExact(_primaryDiscountInput);
    final additionalExact = _additionalDiscountInput.trim().isEmpty
        ? ExactDecimal.zero
        : NumberSanitizer.tryParseExact(_additionalDiscountInput);
    final taxPercentExact = _taxInput.trim().isEmpty
        ? ExactDecimal.zero
        : NumberSanitizer.tryParseExact(_taxInput);

    if (origExact == null ||
        primaryExact == null ||
        additionalExact == null ||
        taxPercentExact == null) {
      _errorMessage = 'Valores numéricos inválidos';
      _clearResults();
      if (notify) notifyListeners();
      return;
    }

    if (origExact.isNegative ||
        primaryExact.isNegative ||
        additionalExact.isNegative ||
        taxPercentExact.isNegative) {
      _errorMessage = 'Los valores no pueden ser negativos';
      _clearResults();
      if (notify) notifyListeners();
      return;
    }

    if (!NumberSanitizer.isWithinCommercialLimit(origExact) ||
        !NumberSanitizer.isWithinCommercialLimit(primaryExact) ||
        !NumberSanitizer.isWithinCommercialLimit(additionalExact) ||
        !NumberSanitizer.isWithinCommercialLimit(taxPercentExact)) {
      _errorMessage = 'El valor excede el límite comercial permitido';
      _clearResults();
      if (notify) notifyListeners();
      return;
    }

    final origRounded = origExact.roundHalfUp(2);
    late final ExactDecimal savedExact;
    late final ExactDecimal subtotalExact;

    if (_discountType == DiscountType.percentage) {
      if (primaryExact.compareTo(ExactDecimal.hundred) > 0 ||
          additionalExact.compareTo(ExactDecimal.hundred) > 0) {
        _errorMessage = 'Los porcentajes de descuento no pueden exceder 100%';
        _clearResults();
        if (notify) notifyListeners();
        return;
      }

      // Commercial penny reconciliation: round each saved step half-up and
      // derive the remaining price by subtraction so savedAmount + subtotal
      // always equals originalPrice exactly.
      final saved1 = (origRounded * primaryExact.divideByPowerOfTen(2))
          .roundHalfUp(2);
      final after1 = origRounded - saved1;

      final saved2 = additionalExact.compareTo(ExactDecimal.zero) > 0
          ? (after1 * additionalExact.divideByPowerOfTen(2)).roundHalfUp(2)
          : ExactDecimal.zero;

      savedExact = saved1 + saved2;
      subtotalExact = after1 - saved2;
    } else {
      final totalFixedDiscount = primaryExact + additionalExact;
      if (totalFixedDiscount.compareTo(origExact) > 0) {
        _errorMessage = 'El descuento no puede ser mayor al precio original';
        _clearResults();
        if (notify) notifyListeners();
        return;
      }

      savedExact = totalFixedDiscount.roundHalfUp(2);
      subtotalExact = origRounded - savedExact;
    }

    final taxAmountExact =
        (subtotalExact * taxPercentExact.divideByPowerOfTen(2)).roundHalfUp(2);
    final finalExact = subtotalExact + taxAmountExact;

    if (!NumberSanitizer.isWithinCommercialLimit(taxAmountExact) ||
        !NumberSanitizer.isWithinCommercialLimit(finalExact)) {
      _errorMessage = 'El valor excede el límite comercial permitido';
      _clearResults();
      if (notify) notifyListeners();
      return;
    }

    _originalPrice = origRounded.toDouble();
    _savedAmount = savedExact.toDouble();
    _subtotal = subtotalExact.toDouble();
    _taxAmount = taxAmountExact.toDouble();
    _finalPrice = finalExact.toDouble();

    if (notify) notifyListeners();
  }

  void _clearResults() {
    _originalPrice = null;
    _subtotal = null;
    _finalPrice = null;
    _savedAmount = null;
    _taxAmount = null;
  }

  void clear() {
    _originalPriceInput = '';
    _primaryDiscountInput = '';
    _additionalDiscountInput = '';
    _hasUserTaxDraft = false;
    _taxInput = _formatDefaultTax(_defaultTax);

    _prefs.remove(originalPriceKey);
    _prefs.remove(primaryDiscountKey);
    _prefs.remove(additionalDiscountKey);
    _prefs.remove(taxKey);

    _clearResults();
    _errorMessage = null;
    notifyListeners();
  }
}
