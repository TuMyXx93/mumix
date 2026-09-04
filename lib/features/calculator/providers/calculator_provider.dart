import 'package:flutter/foundation.dart';
import 'package:math_expressions/math_expressions.dart';

class CalculatorProvider extends ChangeNotifier {
  String _expression = '';
  String _result = '0';
  final GrammarParser _parser = GrammarParser();
  final RealEvaluator _evaluator = RealEvaluator();

  String get expression => _expression;
  String get result => _result;

  static const _operators = ['+', '-', '×', '÷', '%'];

  void append(String value) {
    if (_result == 'Error') {
      _expression = '';
      _result = '0';
    }

    // Prevent duplicate consecutive dots in current number segment
    if (value == '.') {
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

    // Replace operator if another operator is tapped immediately
    if (_operators.contains(value)) {
      if (_expression.isEmpty) {
        if (value == '-') {
          _expression = '-';
          notifyListeners();
        }
        return;
      }
      final lastChar = _expression[_expression.length - 1];
      if (_operators.contains(lastChar)) {
        _expression = _expression.substring(0, _expression.length - 1) + value;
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
    notifyListeners();
  }

  void delete() {
    if (_expression.isNotEmpty) {
      _expression = _expression.substring(0, _expression.length - 1);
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
      // Replace display symbols with math expressions symbols
      String evalExpr = _expression
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll(',', '.');

      // Prevent evaluating if it ends with an operator to avoid FormatException during preview
      if (evalExpr.endsWith('+') ||
          evalExpr.endsWith('-') ||
          evalExpr.endsWith('*') ||
          evalExpr.endsWith('/') ||
          evalExpr.endsWith('%')) {
        if (finalCalculation) {
          _result = 'Error';
          notifyListeners();
        }
        return;
      }

      final exp = _parser.parse(evalExpr);
      final num evalNum = _evaluator.evaluate(exp);
      final double eval = evalNum.toDouble();

      // Clean up the output
      if (eval.isNaN || eval.isInfinite) {
        _result = 'Error';
      } else if (eval == eval.toInt()) {
        _result = eval.toInt().toString();
      } else {
        // Prevent precision loss trailing zeros
        _result = eval
            .toStringAsFixed(6)
            .replaceAll(RegExp(r'0*$'), '')
            .replaceAll(RegExp(r'\.$'), '');
      }

      if (finalCalculation && _result != 'Error') {
        _expression = _result;
      }
    } catch (e) {
      if (finalCalculation) {
        _result = 'Error';
      }
    }

    if (finalCalculation) {
      notifyListeners();
    }
  }
}
