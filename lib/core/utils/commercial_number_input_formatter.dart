import 'package:flutter/services.dart';
import 'exact_decimal.dart';
import 'number_sanitizer.dart';

/// Input formatter for commercial numeric fields that supports smooth live
/// decimal typing (`.` or `,`) while safely normalizing pasted formatted values
/// such as `"50.000"`, `"1.250.000"`, `"$50.000"`, `"$ 1.250.000,50"`, and
/// `"1,250,000.50"`.
class CommercialNumberInputFormatter extends TextInputFormatter {
  CommercialNumberInputFormatter({
    this.maxDecimals = 2,
    this.maxValue = NumberSanitizer.maxCommercialValue,
  }) : assert(maxDecimals >= 0),
       _liveInputPattern = RegExp(
         maxDecimals == 0 ? r'^\d*$' : '^\\d*([.,]\\d{0,$maxDecimals})?\$',
       ),
       _maxDecimal =
           ExactDecimal.fromDouble(maxValue) ?? ExactDecimal.maxCommercial;

  final int maxDecimals;
  final double maxValue;
  final RegExp _liveInputPattern;
  final ExactDecimal _maxDecimal;

  static final RegExp _numericCharPattern = RegExp(r'^[\d.,]$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final newText = newValue.text;
    if (newText.isEmpty) {
      return newValue;
    }

    if (_liveInputPattern.hasMatch(newText)) {
      if (_exceedsMaxLiveValue(newText)) {
        return oldValue;
      }
      return newValue;
    }

    // Preserve natural rejection when typing one extra decimal digit or
    // duplicate separator onto an already-valid live input (prevents
    // `"1.505"` from being reinterpreted as COP thousands `"1505"`).
    final oldText = oldValue.text;
    if (newText.length == oldText.length + 1 &&
        _liveInputPattern.hasMatch(oldText) &&
        _isSingleInsertedNumericChar(oldText, newText)) {
      return oldValue;
    }

    final normalized = NumberSanitizer.normalizeNumberString(newText);
    if (normalized == null) {
      return oldValue;
    }

    var parsed = ExactDecimal.tryParseCanonical(normalized);
    if (parsed == null || parsed.isNegative) {
      return oldValue;
    }

    if (parsed.scale > maxDecimals) {
      parsed = parsed.roundHalfUp(maxDecimals);
    }

    if (parsed.compareTo(_maxDecimal) > 0) {
      return oldValue;
    }

    final formatted = parsed.toCanonicalString(stripTrailingZeros: false);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  bool _exceedsMaxLiveValue(String text) {
    var canonical = text.replaceAll(',', '.');
    if (canonical.endsWith('.')) {
      canonical = canonical.substring(0, canonical.length - 1);
    }
    if (canonical.isEmpty) {
      return false;
    }
    final parsed = ExactDecimal.tryParseCanonical(canonical);
    if (parsed == null) {
      return true;
    }
    return parsed.compareTo(_maxDecimal) > 0;
  }

  bool _isSingleInsertedNumericChar(String oldText, String newText) {
    var prefix = 0;
    while (prefix < oldText.length && oldText[prefix] == newText[prefix]) {
      prefix++;
    }
    var suffix = 0;
    while (suffix < oldText.length - prefix &&
        oldText[oldText.length - 1 - suffix] ==
            newText[newText.length - 1 - suffix]) {
      suffix++;
    }
    if (prefix + suffix != oldText.length) {
      return false;
    }
    final inserted = newText.substring(prefix, newText.length - suffix);
    return inserted.length == 1 && _numericCharPattern.hasMatch(inserted);
  }
}
