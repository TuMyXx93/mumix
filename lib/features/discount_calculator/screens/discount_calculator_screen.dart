import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/commercial_number_input_formatter.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/debouncer.dart';
import '../../../core/widgets/calculator_result_card.dart';
import '../../../core/widgets/currency_input_field.dart';
import '../../settings/providers/settings_provider.dart';
import '../providers/discount_provider.dart';

class DiscountCalculatorScreen extends StatefulWidget {
  const DiscountCalculatorScreen({super.key});

  @override
  State<DiscountCalculatorScreen> createState() =>
      _DiscountCalculatorScreenState();
}

class _DiscountCalculatorScreenState extends State<DiscountCalculatorScreen> {
  final _inputDebouncer = Debouncer(delay: const Duration(milliseconds: 350));
  final _originalPriceController = TextEditingController();
  final _primaryDiscountController = TextEditingController();
  final _additionalDiscountController = TextEditingController();
  final _taxController = TextEditingController();
  final _numberFormatter = CommercialNumberInputFormatter();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<DiscountCalculatorProvider>();
      _originalPriceController.text = provider.originalPriceInput;
      _primaryDiscountController.text = provider.primaryDiscountInput;
      _additionalDiscountController.text = provider.additionalDiscountInput;
      _taxController.text = provider.taxInput;
    });
  }

  void _onInputChanged() {
    _inputDebouncer.run(_calculateDiscount);
  }

  void _calculateDiscount() {
    if (!mounted) return;
    context.read<DiscountCalculatorProvider>().calculateDiscount(
      originalPriceStr: _originalPriceController.text,
      primaryDiscountStr: _primaryDiscountController.text,
      additionalDiscountStr: _additionalDiscountController.text,
      taxStr: _taxController.text,
    );
  }

  void _clearAll() {
    _inputDebouncer.dispose();
    _originalPriceController.clear();
    _primaryDiscountController.clear();
    _additionalDiscountController.clear();
    final provider = context.read<DiscountCalculatorProvider>();
    provider.clear();
    _taxController.text = provider.taxInput;
  }

  String _formatCurrency(double value, String symbol) {
    return CurrencyFormatter.format(value, symbol: symbol);
  }

  @override
  void dispose() {
    _inputDebouncer.dispose();
    _originalPriceController.dispose();
    _primaryDiscountController.dispose();
    _additionalDiscountController.dispose();
    _taxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currencySymbol = context.select<SettingsProvider, String>(
      (s) => s.currencySymbol,
    );

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Calculadora de Descuentos'),
          actions: [
            IconButton(
              tooltip: 'Limpiar todo',
              icon: const Icon(Icons.refresh),
              onPressed: _clearAll,
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 600;
              final inputsSection = _buildInputsSection(currencySymbol);
              final resultsSection = _buildResultsSection(
                currencySymbol,
                showEmptyPlaceholder: isWide,
              );

              if (isWide) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 5,
                            child: SingleChildScrollView(child: inputsSection),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            flex: 4,
                            child: SingleChildScrollView(child: resultsSection),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    inputsSection,
                    const SizedBox(height: 20),
                    resultsSection,
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildInputsSection(String currencySymbol) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Selector<DiscountCalculatorProvider, DiscountType>(
          selector: (_, provider) => provider.discountType,
          builder: (context, discountType, _) {
            return Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 8.0,
                ),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    const Text('Porcentaje (%)', textAlign: TextAlign.center),
                    Switch(
                      value: discountType == DiscountType.fixedAmount,
                      onChanged: (value) {
                        context
                            .read<DiscountCalculatorProvider>()
                            .setDiscountType(
                              value
                                  ? DiscountType.fixedAmount
                                  : DiscountType.percentage,
                            );
                      },
                    ),
                    Text(
                      'Monto Fijo ($currencySymbol)',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                CurrencyInputField(
                  controller: _originalPriceController,
                  labelText: 'Precio Original',
                  prefixIcon: Icons.attach_money,
                  inputFormatters: [_numberFormatter],
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => _onInputChanged(),
                  onClear: _onInputChanged,
                ),
                const SizedBox(height: 16),
                Selector<DiscountCalculatorProvider, DiscountType>(
                  selector: (_, provider) => provider.discountType,
                  builder: (context, discountType, _) {
                    final isPercentage =
                        discountType == DiscountType.percentage;
                    return CurrencyInputField(
                      controller: _primaryDiscountController,
                      labelText: isPercentage
                          ? 'Descuento Principal (%)'
                          : 'Descuento Principal ($currencySymbol)',
                      prefixIcon: isPercentage
                          ? Icons.percent
                          : Icons.money_off,
                      inputFormatters: [_numberFormatter],
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => _onInputChanged(),
                      onClear: _onInputChanged,
                    );
                  },
                ),
                const SizedBox(height: 16),
                Selector<DiscountCalculatorProvider, DiscountType>(
                  selector: (_, provider) => provider.discountType,
                  builder: (context, discountType, _) {
                    final isPercentage =
                        discountType == DiscountType.percentage;
                    return CurrencyInputField(
                      controller: _additionalDiscountController,
                      labelText: isPercentage
                          ? 'Descuento Adicional Sucesivo (%)'
                          : 'Descuento Adicional ($currencySymbol)',
                      hintText: 'Opcional',
                      prefixIcon: isPercentage
                          ? Icons.percent
                          : Icons.money_off,
                      inputFormatters: [_numberFormatter],
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => _onInputChanged(),
                      onClear: _onInputChanged,
                    );
                  },
                ),
                const SizedBox(height: 16),
                CurrencyInputField(
                  controller: _taxController,
                  labelText: 'Impuestos / IVA (%) (Opcional)',
                  prefixIcon: Icons.account_balance,
                  inputFormatters: [_numberFormatter],
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => _onInputChanged(),
                  onClear: _onInputChanged,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultsSection(
    String currencySymbol, {
    required bool showEmptyPlaceholder,
  }) {
    return Consumer<DiscountCalculatorProvider>(
      builder: (context, provider, _) {
        final hasResult =
            provider.finalPrice != null && provider.savedAmount != null;

        return AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (provider.errorMessage != null)
                CalculatorErrorCard(message: provider.errorMessage!),
              if (hasResult)
                CalculatorResultCard(
                  title: 'Resumen del Descuento',
                  rows: [
                    CalculatorResultRow(
                      label: 'Precio Original:',
                      formattedValue: _formatCurrency(
                        provider.originalPrice ?? 0.0,
                        currencySymbol,
                      ),
                    ),
                    CalculatorResultRow(
                      label: 'Total Ahorrado:',
                      formattedValue: _formatCurrency(
                        provider.savedAmount!,
                        currencySymbol,
                      ),
                      isNegative: true,
                    ),
                    if ((provider.taxAmount ?? 0.0) > 0) ...[
                      CalculatorResultRow(
                        label: 'Subtotal:',
                        formattedValue: _formatCurrency(
                          provider.subtotal!,
                          currencySymbol,
                        ),
                      ),
                      CalculatorResultRow(
                        label: 'Impuestos:',
                        formattedValue: _formatCurrency(
                          provider.taxAmount!,
                          currencySymbol,
                        ),
                      ),
                    ],
                  ],
                  finalLabel: 'Precio Final a Pagar',
                  finalFormattedValue: _formatCurrency(
                    provider.finalPrice!,
                    currencySymbol,
                  ),
                ),
              if (!hasResult &&
                  provider.errorMessage == null &&
                  showEmptyPlaceholder)
                const _EmptySummaryCard(
                  message:
                      'Ingresa el precio original y el descuento para ver el resumen aquí.',
                ),
            ],
          ),
        );
      },
    );
  }
}

class _EmptySummaryCard extends StatelessWidget {
  const _EmptySummaryCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_rounded,
              size: 40,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              'Resumen Financiero',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
