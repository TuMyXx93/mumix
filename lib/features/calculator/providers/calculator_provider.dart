import 'package:flutter/foundation.dart';
import 'package:math_expressions/math_expressions.dart';
import '../../../core/utils/exact_decimal.dart';

class CalculatorProvider extends ChangeNotifier {
  String _expression = '';
  String _result = '0';
  bool _hasError = false;
  final GrammarParser _parser = GrammarParser();
  final RealEvaluator _evaluator = RealEvaluator();

  String get expression => _expression;
  String get result => _result;
  bool get hasError => _hasError;

  static const List<String> _binaryOperators = ['+', '-', '×', '÷'];
  static final RegExp _digitOrDotPattern = RegExp(r'^[\d.]+$');
  static final RegExp _scientificTokenPattern = RegExp(
    r'(\d+(?:\.\d+)?)[eE]([+-]?\d+)',
  );
  static final RegExp _endsWithScientificToken = RegExp(
    r'\d(?:\.\d+)?[eE][+-]?\d+$',
  );
  static final RegExp _trailingScientificIncomplete = RegExp(r'\d[eE][+-]?$');

  void append(String value) {
    if (_hasError) {
      _expression = '';
      _result = '0';
      _hasError = false;
    }

    // Postfix commercial percentage operator
    if (value == '%') {
      if (_expression.isEmpty) return;
      final lastChar = _expression[_expression.length - 1];
      if (!RegExp(r'\d').hasMatch(lastChar)) return;
      _expression += '%';
      _calculatePreview();
      notifyListeners();
      return;
    }

    // Prevent typing digits or decimal dot directly after a postfix `%`
    if (_expression.endsWith('%') && _digitOrDotPattern.hasMatch(value)) {
      return;
    }

    // Prevent duplicate consecutive dots in current number segment or inside
    // a scientific-notation exponent (e.g. `1e-7`).
    if (value == '.') {
      if (_endsWithScientificToken.hasMatch(_expression)) return;
      final lastOperatorIdx = _expression.lastIndexOf(RegExp(r'[\+\-×÷%]'));
      final currentSegment = lastOperatorIdx == -1
          ? _expression
          : _expression.substring(lastOperatorIdx + 1);
      if (currentSegment.contains('.')) return;
      if (currentSegment.isEmpty) {
        _expression += '0.';
        _calculatePreview();
        notifyListeners();
        return;
      }
    }

    // Prevent leading double zeros
    if (value == '00') {
      if (_expression.isEmpty || _expression == '0') {
        _expression = '0';
        notifyListeners();
        return;
      }
    }

    // Handle binary operators and protect leading unary minus
    if (_binaryOperators.contains(value)) {
      if (_expression.isEmpty) {
        if (value == '-') {
          _expression = '-';
          notifyListeners();
        }
        return;
      }
      if (_expression == '-') {
        return;
      }
      final lastChar = _expression[_expression.length - 1];
      if (_binaryOperators.contains(lastChar)) {
        _expression = _expression.substring(0, _expression.length - 1) + value;
        _calculatePreview();
        notifyListeners();
        return;
      }
    }

    _expression += value;
    _calculatePreview();
    notifyListeners();
  }

  void clear() {
    _expression = '';
    _result = '0';
    _hasError = false;
    notifyListeners();
  }

  void delete() {
    if (_expression.isNotEmpty) {
      _expression = _expression.substring(0, _expression.length - 1);
      _hasError = false;
      if (_expression.isEmpty) {
        _result = '0';
      } else {
        _calculatePreview();
      }
      notifyListeners();
    }
  }

  void calculate() {
    if (_expression.isEmpty) return;
    _calculatePreview(finalCalculation: true);
  }

  void _calculatePreview({bool finalCalculation = false}) {
    if (_expression.isEmpty) return;

    try {
      String evalExpr = _expression
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll(',', '.');

      if (_trailingScientificIncomplete.hasMatch(evalExpr)) {
        if (finalCalculation) {
          _result = 'Error';
          _hasError = true;
          notifyListeners();
        }
        return;
      }

      final endsWithBinaryOperator =
          evalExpr.endsWith('+') ||
          evalExpr.endsWith('-') ||
          evalExpr.endsWith('*') ||
          evalExpr.endsWith('/');

      if (endsWithBinaryOperator) {
        if (finalCalculation) {
          _result = 'Error';
          _hasError = true;
          notifyListeners();
          return;
        }
        evalExpr = evalExpr.replaceFirst(RegExp(r'[+\-*/]+$'), '');
        if (evalExpr.isEmpty) {
          _result = '0';
          return;
        }
      }

      final normalizedSci = _preprocessScientificNotation(evalExpr);
      final processedExpr = _preprocessPercentages(normalizedSci);
      if (processedExpr == null) {
        if (finalCalculation) {
          _result = 'Error';
          _hasError = true;
          notifyListeners();
        }
        return;
      }

      final exp = _parser.parse(processedExpr);
      final num evalNum = _evaluator.evaluate(exp);
      final double eval = evalNum.toDouble();

      if (!eval.isFinite) {
        if (finalCalculation) {
          _result = 'Error';
          _hasError = true;
          notifyListeners();
        }
        return;
      }

      _result = _formatResult(eval);
      _hasError = false;

      if (finalCalculation) {
        _expression = _result;
      }
    } catch (_) {
      if (finalCalculation) {
        _result = 'Error';
        _hasError = true;
      }
    }

    if (finalCalculation) {
      notifyListeners();
    }
  }

  /// Converts scientific-notation tokens like `1e-7` or `1e+12` into
  /// `math_expressions`-compatible power expressions `(1*10^(-7))`.
  String _preprocessScientificNotation(String rawExpr) {
    return rawExpr.replaceAllMapped(_scientificTokenPattern, (match) {
      final mantissa = match.group(1)!;
      final exponent = match.group(2)!.replaceFirst('+', '');
      return '($mantissa*10^($exponent))';
    });
  }

  /// Converts postfix commercial percentages into standard arithmetic:
  /// - `50%` -> `(50/100)`
  /// - `200+10%` -> `220` (`200 + 200 * 10 / 100`)
  /// - `200-10%` -> `180` (`200 - 200 * 10 / 100`)
  /// - `200*10%` -> `200*(10/100)`
  /// - `200/50%` -> `200/(50/100)`
  String? _preprocessPercentages(String rawExpr) {
    var expr = rawExpr;

    while (expr.contains('%')) {
      final pctIdx = expr.indexOf('%');
      var numStart = pctIdx;
      while (numStart > 0 && RegExp(r'[\d.]').hasMatch(expr[numStart - 1])) {
        numStart--;
      }

      final pctNumStr = expr.substring(numStart, pctIdx);
      final pctExact = ExactDecimal.tryParseCanonical(pctNumStr);
      if (pctNumStr.isEmpty || pctExact == null) {
        return null;
      }

      if (numStart == 0) {
        expr = '($pctNumStr/100)${expr.substring(pctIdx + 1)}';
        continue;
      }

      final prevOp = expr[numStart - 1];
      if (prevOp == '*' || prevOp == '/') {
        expr =
            '${expr.substring(0, numStart)}($pctNumStr/100)${expr.substring(pctIdx + 1)}';
        continue;
      }

      if (prevOp == '+' || prevOp == '-') {
        final baseExpr = expr.substring(0, numStart - 1);
        if (baseExpr.isEmpty) {
          expr =
              '${expr.substring(0, numStart)}($pctNumStr/100)${expr.substring(pctIdx + 1)}';
          continue;
        }

        final baseParsed = _parser.parse(baseExpr);
        final baseNum = _evaluator.evaluate(baseParsed).toDouble();
        if (!baseNum.isFinite) return null;

        final baseExact = ExactDecimal.fromDouble(baseNum);
        if (baseExact == null) return null;

        final delta = baseExact * pctExact.divideByPowerOfTen(2);
        final combined = prevOp == '+' ? baseExact + delta : baseExact - delta;
        expr =
            '${combined.toCanonicalString(stripTrailingZeros: true)}${expr.substring(pctIdx + 1)}';
        continue;
      }

      return null;
    }

    return expr;
  }

  String _formatResult(double eval) {
    if (!eval.isFinite) return 'Error';
    if (eval == 0.0) return '0';

    final absEval = eval.abs();
    if (absEval < 1e-6 || absEval >= 1e12) {
      final expStr = eval.toStringAsExponential(6);
      final parts = expStr.split('e');
      final mantissa = parts[0]
          .replaceFirst(RegExp(r'0+$'), '')
          .replaceFirst(RegExp(r'\.$'), '');
      return '${mantissa}e${parts[1]}';
    }

    final exact = ExactDecimal.tryParseCanonical(eval.toStringAsPrecision(12));
    if (exact == null) return eval.toString();
    return exact.toCanonicalString(stripTrailingZeros: true);
  }
}
