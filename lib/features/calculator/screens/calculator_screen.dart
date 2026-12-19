import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/calculator_provider.dart';

class CalculatorScreen extends StatelessWidget {
  const CalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculadora'),
      ),
      body: Consumer<CalculatorProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              Expanded(
                flex: 1,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  alignment: Alignment.bottomRight,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        provider.expression.isEmpty ? '0' : provider.expression,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.right,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        provider.result,
                        style: theme.textTheme.displayLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: provider.result == 'Error'
                              ? colorScheme.error
                              : colorScheme.onSurface,
                        ),
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                flex: 2,
                child: Container(
                  color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                _CalcButton(label: 'C', color: colorScheme.error, onTap: () => provider.clear()),
                                _CalcButton(
                                  label: '⌫',
                                  color: colorScheme.primary,
                                  onTap: () => provider.delete(),
                                  onLongPress: () => provider.clear(),
                                ),
                                _CalcButton(label: '%', color: colorScheme.primary, onTap: () => provider.append('%')),
                                _CalcButton(label: '÷', color: colorScheme.primary, onTap: () => provider.append('÷')),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                _CalcButton(label: '7', onTap: () => provider.append('7')),
                                _CalcButton(label: '8', onTap: () => provider.append('8')),
                                _CalcButton(label: '9', onTap: () => provider.append('9')),
                                _CalcButton(label: '×', color: colorScheme.primary, onTap: () => provider.append('×')),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                _CalcButton(label: '4', onTap: () => provider.append('4')),
                                _CalcButton(label: '5', onTap: () => provider.append('5')),
                                _CalcButton(label: '6', onTap: () => provider.append('6')),
                                _CalcButton(label: '-', color: colorScheme.primary, onTap: () => provider.append('-')),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                _CalcButton(label: '1', onTap: () => provider.append('1')),
                                _CalcButton(label: '2', onTap: () => provider.append('2')),
                                _CalcButton(label: '3', onTap: () => provider.append('3')),
                                _CalcButton(label: '+', color: colorScheme.primary, onTap: () => provider.append('+')),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                _CalcButton(label: '00', onTap: () => provider.append('00')),
                                _CalcButton(label: '0', onTap: () => provider.append('0')),
                                _CalcButton(label: '.', onTap: () => provider.append('.')),
                                _CalcButton(
                                  label: '=',
                                  color: colorScheme.onPrimary,
                                  backgroundColor: colorScheme.primary,
                                  onTap: () => provider.calculate(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CalcButton extends StatelessWidget {
  const _CalcButton({
    required this.label,
    required this.onTap,
    this.onLongPress,
    this.color,
    this.backgroundColor,
  });

  final String label;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Color? color;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6.0),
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
    );
  }
}
