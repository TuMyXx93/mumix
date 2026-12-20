import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/commercial_number_input_formatter.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/debouncer.dart';
import '../../../core/widgets/calculator_result_card.dart';
import '../../../core/widgets/currency_input_field.dart';
import '../../settings/providers/settings_provider.dart';
import '../providers/sales_price_provider.dart';

class SalesPriceCalculatorScreen extends StatefulWidget {
  const SalesPriceCalculatorScreen({super.key});

  @override
  State<SalesPriceCalculatorScreen> createState() =>
      _SalesPriceCalculatorScreenState();
}

class _SalesPriceCalculatorScreenState
    extends State<SalesPriceCalculatorScreen> {
  final _inputDebouncer = Debouncer(delay: const Duration(milliseconds: 350));
  final _costController = TextEditingController();
  final _profitController = TextEditingController();
  final _taxController = TextEditingController();
  final _numberFormatter = CommercialNumberInputFormatter();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<SalesPriceProvider>();
      _costController.text = provider.costInput;
      _profitController.text = provider.profitPercentInput;
      _taxController.text = provider.taxInput;
    });
  }

  void _onInputChanged() {
    _inputDebouncer.run(_calculateSalePrice);
  }

  void _calculateSalePrice() {
    if (!mounted) return;
    context.read<SalesPriceProvider>().calculatePrice(
      costStr: _costController.text,
      profitPercentStr: _profitController.text,
      taxStr: _taxController.text,
    );
  }

  void _clearAll() {
    _inputDebouncer.dispose();
    _costController.clear();
    _profitController.clear();
    final provider = context.read<SalesPriceProvider>();
    provider.clear();
    _taxController.text = provider.taxInput;
  }

  String _formatCurrency(double value, String symbol) {
    return CurrencyFormatter.format(value, symbol: symbol);
  }

  @override
  void dispose() {
    _inputDebouncer.dispose();
    _costController.dispose();
    _profitController.dispose();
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
          title: const Text('Precio de Venta'),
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
              final inputsSection = _buildInputsSection();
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

  Widget _buildInputsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Selector<SalesPriceProvider, MarginType>(
          selector: (_, provider) => provider.marginType,
          builder: (context, marginType, _) {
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
                    const Text('Sobre Costo', textAlign: TextAlign.center),
                    Switch(
                      value: marginType == MarginType.margin,
                      onChanged: (value) {
                        context.read<SalesPriceProvider>().setMarginType(
                          value ? MarginType.margin : MarginType.markup,
                        );
                      },
                    ),
                    const Text(
                      'Sobre Venta (Pro)',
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
                  controller: _costController,
                  labelText: 'Costo Base del Producto',
                  prefixIcon: Icons.inventory,
                  inputFormatters: [_numberFormatter],
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => _onInputChanged(),
                  onClear: _onInputChanged,
                ),
                const SizedBox(height: 16),
                CurrencyInputField(
                  controller: _profitController,
                  labelText: 'Porcentaje de Ganancia (%)',
                  prefixIcon: Icons.trending_up,
                  inputFormatters: [_numberFormatter],
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => _onInputChanged(),
                  onClear: _onInputChanged,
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
    return Consumer<SalesPriceProvider>(
      builder: (context, provider, _) {
        final hasResult = provider.finalPrice != null;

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
                  title: 'Resumen Financiero',
                  rows: [
                    CalculatorResultRow(
                      label: 'Precio sin impuestos:',
                      formattedValue: _formatCurrency(
                        provider.baseSalePrice!,
                        currencySymbol,
                      ),
                    ),
                    CalculatorResultRow(
                      label: 'Ganancia Neta:',
                      formattedValue: _formatCurrency(
                        provider.profitAmount!,
                        currencySymbol,
                      ),
                    ),
                    if ((provider.taxAmount ?? 0.0) > 0)
                      CalculatorResultRow(
                        label: 'Impuestos:',
                        formattedValue: _formatCurrency(
                          provider.taxAmount!,
                          currencySymbol,
                        ),
                      ),
                  ],
                  finalLabel: 'Precio Final (Venta)',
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
                      'Ingresa el costo y el porcentaje de ganancia para ver el precio sugerido aquí.',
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
