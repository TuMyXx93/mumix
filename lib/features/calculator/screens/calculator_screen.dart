import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/calculator_provider.dart';

class CalculatorScreen extends StatelessWidget {
  const CalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Calculadora')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isCompactLandscape =
              constraints.maxHeight < 500 &&
              constraints.maxWidth > constraints.maxHeight;

          if (isCompactLandscape) {
            return SafeArea(
              top: false,
              child: Row(
                children: [
                  const Expanded(
                    flex: 2,
                    child: _CalculatorDisplay(compact: true),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    flex: 3,
                    child: ColoredBox(
                      color: colorScheme.surfaceContainerHighest.withValues(
                        alpha: 0.3,
                      ),
                      child: const _CalculatorKeypad(compact: true),
                    ),
                  ),
                ],
              ),
            );
          }

          final isWidePortrait = constraints.maxWidth >= 600;
          final verticalLayout = Column(
            children: [
              const Expanded(
                flex: 1,
                child: _CalculatorDisplay(compact: false),
              ),
              const Divider(height: 1),
              Expanded(
                flex: 2,
                child: ColoredBox(
                  color: colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.3,
                  ),
                  child: const SafeArea(
                    top: false,
                    child: _CalculatorKeypad(compact: false),
                  ),
                ),
              ),
            ],
          );

          if (isWidePortrait) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: verticalLayout,
              ),
            );
          }

          return verticalLayout;
        },
      ),
    );
  }
}

class _CalculatorDisplay extends StatelessWidget {
  const _CalculatorDisplay({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Selector<
      CalculatorProvider,
      ({String expression, String result, bool hasError})
    >(
      selector: (_, provider) => (
        expression: provider.expression,
        result: provider.result,
        hasError: provider.hasError,
      ),
      builder: (context, state, _) {
        final expressionText = state.expression.isEmpty
            ? '0'
            : state.expression;
        final resultStyle =
            (compact
                    ? theme.textTheme.displaySmall
                    : theme.textTheme.displayLarge)
                ?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: state.hasError || state.result == 'Error'
                      ? colorScheme.error
                      : colorScheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                );

        return Container(
          padding: EdgeInsets.all(compact ? 16 : 24),
          alignment: Alignment.bottomRight,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true,
                child: Text(
                  expressionText,
                  maxLines: 1,
                  softWrap: false,
                  textAlign: TextAlign.right,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              SizedBox(height: compact ? 6 : 8),
              Align(
                alignment: Alignment.centerRight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    state.result,
                    maxLines: 1,
                    textAlign: TextAlign.right,
                    style: resultStyle,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CalculatorKeypad extends StatelessWidget {
  const _CalculatorKeypad({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final provider = context.read<CalculatorProvider>();
    final buttonPadding = compact ? 3.0 : 6.0;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 16,
        vertical: compact ? 8 : 16,
      ),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                _CalcButton(
                  label: 'C',
                  semanticLabel: 'Limpiar todo',
                  color: colorScheme.error,
                  padding: buttonPadding,
                  onTap: provider.clear,
                ),
                _CalcButton(
                  label: '⌫',
                  semanticLabel: 'Borrar último carácter',
                  color: colorScheme.primary,
                  padding: buttonPadding,
                  onTap: provider.delete,
                  onLongPress: provider.clear,
                ),
                _CalcButton(
                  label: '%',
                  semanticLabel: 'Porcentaje',
                  color: colorScheme.primary,
                  padding: buttonPadding,
                  onTap: () => provider.append('%'),
                ),
                _CalcButton(
                  label: '÷',
                  semanticLabel: 'Dividir',
                  color: colorScheme.primary,
                  padding: buttonPadding,
                  onTap: () => provider.append('÷'),
                ),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                _CalcButton(
                  label: '7',
                  semanticLabel: '7',
                  padding: buttonPadding,
                  onTap: () => provider.append('7'),
                ),
                _CalcButton(
                  label: '8',
                  semanticLabel: '8',
                  padding: buttonPadding,
                  onTap: () => provider.append('8'),
                ),
                _CalcButton(
                  label: '9',
                  semanticLabel: '9',
                  padding: buttonPadding,
                  onTap: () => provider.append('9'),
                ),
                _CalcButton(
                  label: '×',
                  semanticLabel: 'Multiplicar',
                  color: colorScheme.primary,
                  padding: buttonPadding,
                  onTap: () => provider.append('×'),
                ),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                _CalcButton(
                  label: '4',
                  semanticLabel: '4',
                  padding: buttonPadding,
                  onTap: () => provider.append('4'),
                ),
                _CalcButton(
                  label: '5',
                  semanticLabel: '5',
                  padding: buttonPadding,
                  onTap: () => provider.append('5'),
                ),
                _CalcButton(
                  label: '6',
                  semanticLabel: '6',
                  padding: buttonPadding,
                  onTap: () => provider.append('6'),
                ),
                _CalcButton(
                  label: '-',
                  semanticLabel: 'Restar',
                  color: colorScheme.primary,
                  padding: buttonPadding,
                  onTap: () => provider.append('-'),
                ),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                _CalcButton(
                  label: '1',
                  semanticLabel: '1',
                  padding: buttonPadding,
                  onTap: () => provider.append('1'),
                ),
                _CalcButton(
                  label: '2',
                  semanticLabel: '2',
                  padding: buttonPadding,
                  onTap: () => provider.append('2'),
                ),
                _CalcButton(
                  label: '3',
                  semanticLabel: '3',
                  padding: buttonPadding,
                  onTap: () => provider.append('3'),
                ),
                _CalcButton(
                  label: '+',
                  semanticLabel: 'Sumar',
                  color: colorScheme.primary,
                  padding: buttonPadding,
                  onTap: () => provider.append('+'),
                ),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                _CalcButton(
                  label: '00',
                  semanticLabel: 'Doble cero',
                  padding: buttonPadding,
                  onTap: () => provider.append('00'),
                ),
                _CalcButton(
                  label: '0',
                  semanticLabel: '0',
                  padding: buttonPadding,
                  onTap: () => provider.append('0'),
                ),
                _CalcButton(
                  label: '.',
                  semanticLabel: 'Punto decimal',
                  padding: buttonPadding,
                  onTap: () => provider.append('.'),
                ),
                _CalcButton(
                  label: '=',
                  semanticLabel: 'Igual',
                  color: colorScheme.onPrimary,
                  backgroundColor: colorScheme.primary,
                  padding: buttonPadding,
                  onTap: provider.calculate,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CalcButton extends StatelessWidget {
  const _CalcButton({
    required this.label,
    required this.semanticLabel,
    required this.onTap,
    required this.padding,
    this.onLongPress,
    this.color,
    this.backgroundColor,
  });

  final String label;
  final String semanticLabel;
  final VoidCallback onTap;
  final double padding;
  final VoidCallback? onLongPress;
  final Color? color;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Semantics(
          button: true,
          label: semanticLabel,
          excludeSemantics: true,
          child: Material(
            color: backgroundColor ?? Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                HapticFeedback.lightImpact();
                onTap();
              },
              onLongPress: onLongPress != null
                  ? () {
                      HapticFeedback.mediumImpact();
                      onLongPress!();
                    }
                  : null,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: color ?? theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
