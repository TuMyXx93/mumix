import 'package:flutter/material.dart';

/// Shared Material 3 error card for calculator validation messages.
class CalculatorErrorCard extends StatelessWidget {
  const CalculatorErrorCard({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      color: colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          message,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onErrorContainer,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

/// Shared Material 3 summary row using tabular figures and explicit negation.
class CalculatorResultRow extends StatelessWidget {
  const CalculatorResultRow({
    super.key,
    required this.label,
    required this.formattedValue,
    this.isNegative = false,
    this.valueColor,
  });

  final String label;
  final String formattedValue;
  final bool isNegative;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final effectiveValueColor = valueColor ?? colorScheme.onPrimaryContainer;
    final displayValue = isNegative ? '-$formattedValue' : formattedValue;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              displayValue,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: effectiveValueColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared Material 3 summary card with strict onPrimaryContainer contrast.
class CalculatorResultCard extends StatelessWidget {
  const CalculatorResultCard({
    super.key,
    required this.title,
    required this.rows,
    required this.finalLabel,
    required this.finalFormattedValue,
  });

  final String title;
  final List<Widget> rows;
  final String finalLabel;
  final String finalFormattedValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dividerColor = colorScheme.onPrimaryContainer.withValues(alpha: 0.2);

    return Card(
      color: colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                color: colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            Divider(color: dividerColor),
            ...rows,
            Divider(color: dividerColor),
            Text(
              finalLabel,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  finalFormattedValue,
                  maxLines: 1,
                  softWrap: false,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
