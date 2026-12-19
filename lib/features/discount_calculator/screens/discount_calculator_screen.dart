import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/commercial_number_input_formatter.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/debouncer.dart';
import '../../../core/utils/number_sanitizer.dart';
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
  bool _isRestoring = false;

  @override
  void initState() {
    super.initState();
    _originalPriceController.addListener(_onInputChanged);
    _primaryDiscountController.addListener(_onInputChanged);
    _additionalDiscountController.addListener(_onInputChanged);
    _taxController.addListener(_onInputChanged);
    // Restaurar los valores guardados en el Provider al volver a entrar a la pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<DiscountCalculatorProvider>();
      _isRestoring = true;
      try {
        if (provider.originalPriceInput.isNotEmpty) {
          _originalPriceController.text = provider.originalPriceInput;
          _primaryDiscountController.text = provider.primaryDiscountInput;
          _additionalDiscountController.text = provider.additionalDiscountInput;
        }
        if (provider.taxInput.isNotEmpty) {
          _taxController.text = provider.taxInput;
        }
      } finally {
        _isRestoring = false;
      }
    });
  }

  void _onInputChanged() {
    if (_isRestoring) return;
    _inputDebouncer.run(_calculateDiscount);
  }

  void _calculateDiscount() {
    context.read<DiscountCalculatorProvider>().calculateDiscount(
      originalPriceStr: _originalPriceController.text,
      primaryDiscountStr: _primaryDiscountController.text,
      additionalDiscountStr: _additionalDiscountController.text,
      taxStr: _taxController.text,
    );
  }

  String _formatCurrency(double value, String symbol) {
    return CurrencyFormatter.format(value, symbol: symbol);
  }

  @override
  void dispose() {
    _originalPriceController.removeListener(_onInputChanged);
    _primaryDiscountController.removeListener(_onInputChanged);
    _additionalDiscountController.removeListener(_onInputChanged);
    _taxController.removeListener(_onInputChanged);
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
              icon: const Icon(Icons.refresh),
              onPressed: () {
                _inputDebouncer.dispose();
                _isRestoring = true;
                try {
                  _originalPriceController.clear();
                  _primaryDiscountController.clear();
                  _additionalDiscountController.clear();
                  _taxController.clear();
                  final provider = context.read<DiscountCalculatorProvider>();
                  provider.clear();
                  _taxController.text = provider.taxInput;
                } finally {
                  _isRestoring = false;
                }
              },
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            16.0,
            16.0,
            16.0,
            16.0 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Tipo de Descuento Toggle
              Consumer<DiscountCalculatorProvider>(
                builder: (context, provider, child) {
                  return Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          const Text(
                            'Porcentaje (%)',
                            textAlign: TextAlign.center,
                          ),
                          Switch(
                            value:
                                provider.discountType ==
                                DiscountType.fixedAmount,
                            onChanged: (value) {
                              provider.setDiscountType(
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
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _originalPriceController,
                        decoration: InputDecoration(
                          labelText: 'Precio Original',
                          prefixIcon: const Icon(Icons.attach_money),
                          suffixIcon: _buildClearFieldButton(
                            _originalPriceController,
                          ),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [_numberFormatter],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor ingrese el precio';
                          }
                          if (NumberSanitizer.tryParse(value) == null) {
                            return 'Por favor ingrese un número válido';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Consumer<DiscountCalculatorProvider>(
                        builder: (context, provider, child) {
                          bool isPercentage =
                              provider.discountType == DiscountType.percentage;
                          return TextFormField(
                            controller: _primaryDiscountController,
                            decoration: InputDecoration(
                              labelText: isPercentage
                                  ? 'Descuento Principal (%)'
                                  : 'Descuento Principal ($currencySymbol)',
                              prefixIcon: Icon(
                                isPercentage ? Icons.percent : Icons.money_off,
                              ),
                              suffixIcon: _buildClearFieldButton(
                                _primaryDiscountController,
                              ),
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: [_numberFormatter],
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Por favor ingrese el descuento';
                              }
                              final discount = NumberSanitizer.tryParse(value);
                              if (discount == null) {
                                return 'Por favor ingrese un número válido';
                              }
                              if (isPercentage &&
                                  (discount < 0 || discount > 100)) {
                                return 'El porcentaje debe estar entre 0 y 100';
                              }
                              return null;
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      Consumer<DiscountCalculatorProvider>(
                        builder: (context, provider, child) {
                          bool isPercentage =
                              provider.discountType == DiscountType.percentage;
                          return TextFormField(
                            controller: _additionalDiscountController,
                            decoration: InputDecoration(
                              labelText: isPercentage
                                  ? 'Descuento Adicional Sucesivo (%)'
                                  : 'Descuento Adicional ($currencySymbol)',
                              prefixIcon: Icon(
                                isPercentage ? Icons.percent : Icons.money_off,
                              ),
                              suffixIcon: _buildClearFieldButton(
                                _additionalDiscountController,
                              ),
                              hintText: 'Opcional',
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: [_numberFormatter],
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _taxController,
                        decoration: InputDecoration(
                          labelText: 'Impuestos / IVA (%) (Opcional)',
                          prefixIcon: const Icon(Icons.account_balance),
                          suffixIcon: _buildClearFieldButton(_taxController),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [_numberFormatter],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Consumer<DiscountCalculatorProvider>(
                builder: (context, provider, child) {
                  return AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    child: Column(
                      children: [
                        if (provider.errorMessage != null)
                          Card(
                            color: Theme.of(context).colorScheme.errorContainer,
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Text(
                                provider.errorMessage!,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        if (provider.finalPrice != null &&
                            provider.savedAmount != null)
                          Card(
                            elevation: 4,
                            color: Theme.of(
                              context,
                            ).colorScheme.primaryContainer,
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Resumen del Descuento',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                    textAlign: TextAlign.center,
                                  ),
                                  const Divider(),
                                  _buildResultRow(
                                    'Precio Original:',
                                    provider.originalPrice ?? 0.0,
                                    currencySymbol,
                                  ),
                                  _buildResultRow(
                                    'Total Ahorrado:',
                                    provider.savedAmount!,
                                    currencySymbol,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                                  if (provider.taxAmount! > 0) ...[
                                    _buildResultRow(
                                      'Subtotal:',
                                      provider.subtotal!,
                                      currencySymbol,
                                    ),
                                    _buildResultRow(
                                      'Impuestos:',
                                      provider.taxAmount!,
                                      currencySymbol,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.error,
                                    ),
                                  ],
                                  const Divider(),
                                  Text(
                                    'Precio Final a Pagar: ${_formatCurrency(provider.finalPrice!, currencySymbol)}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultRow(
    String label,
    double value,
    String currencySymbol, {
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 16))),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              (color == Theme.of(context).colorScheme.primary ? '-' : '') +
                  _formatCurrency(value, currencySymbol),
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClearFieldButton(TextEditingController controller) {
    return IconButton(
      tooltip: 'Limpiar campo',
      icon: const Icon(Icons.close_rounded, size: 18),
      onPressed: () {
        controller.clear();
      },
    );
  }
}
