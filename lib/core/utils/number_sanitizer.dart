/// Centralized number parsing and sanitizing utility.
/// Provides robust handling of localized decimal separators (comma vs dot)
/// and defensive floating-point commercial rounding.
class NumberSanitizer {
  /// Parses numeric string tolerating both dot (.) and comma (,) decimal separators.
  /// Returns `null` if the string cannot be parsed as a valid finite number.
  static double? tryParse(String? input) {
    if (input == null) return null;
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;

    // Normalize comma to dot
    final normalized = trimmed.replaceAll(',', '.');
    final parsed = double.tryParse(normalized);

    if (parsed == null || parsed.isNaN || parsed.isInfinite) {
      return null;
    }
    return parsed;
  }

  /// Performs commercial rounding to the specified [decimals] places
  /// to eliminate binary floating point representation drifts (e.g. 0.30000000000000004).
  static double roundCommercial(double value, {int decimals = 2}) {
    if (value.isNaN || value.isInfinite) return value;
    final factor = decimals == 0 ? 1.0 : (decimals == 2 ? 100.0 : 1000.0);
    return (value * factor).roundToDouble() / factor;
  }
}
