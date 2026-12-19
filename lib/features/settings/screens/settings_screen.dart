import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/utils/commercial_number_input_formatter.dart';
import '../../../core/utils/number_sanitizer.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _taxController;
  late TextEditingController _currencyController;
  final _taxFormatter = CommercialNumberInputFormatter(
    maxDecimals: 2,
    maxValue: 999.99,
  );
  String? _taxError;
  String? _currencyError;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsProvider>();
    _taxController = TextEditingController(
      text: settings.defaultTax.toString(),
    );
    _currencyController = TextEditingController(text: settings.currencySymbol);
  }

  @override
  void dispose() {
    _taxController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    final settings = context.read<SettingsProvider>();
    final parsedTax = NumberSanitizer.tryParse(_taxController.text);
    final trimmedSymbol = _currencyController.text.trim();

    String? taxError;
    if (parsedTax == null) {
      taxError = 'Ingrese un porcentaje de impuesto válido';
    } else if (parsedTax < SettingsProvider.minTaxRate ||
        parsedTax > SettingsProvider.maxTaxRate) {
      taxError = 'El impuesto debe estar entre 0% y 100%';
    }

    String? currencyError;
    if (trimmedSymbol.isEmpty) {
      currencyError = 'El símbolo de moneda no puede estar vacío';
    } else if (trimmedSymbol.length >
        SettingsProvider.maxCurrencySymbolLength) {
      currencyError =
          'Máximo ${SettingsProvider.maxCurrencySymbolLength} caracteres';
    }

    if (taxError != null || currencyError != null) {
      setState(() {
        _taxError = taxError;
        _currencyError = currencyError;
      });
      return;
    }

    final taxSaved = await settings.setDefaultTax(parsedTax!);
    final symbolSaved = await settings.setCurrencySymbol(trimmedSymbol);

    if (!mounted) return;

    if (!taxSaved || !symbolSaved) {
      setState(() {
        _taxError = taxSaved ? null : 'El impuesto debe estar entre 0% y 100%';
        _currencyError = symbolSaved
            ? null
            : 'Ingrese un símbolo de moneda válido';
      });
      return;
    }

    setState(() {
      _taxError = null;
      _currencyError = null;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Configuración guardada')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Preferencias Globales',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _taxController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [_taxFormatter],
                      onChanged: (_) {
                        if (_taxError != null) {
                          setState(() => _taxError = null);
                        }
                      },
                      decoration: InputDecoration(
                        labelText: 'Impuesto por defecto (%)',
                        hintText: 'Ej. 19.0',
                        prefixIcon: const Icon(Icons.percent_rounded),
                        errorText: _taxError,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _currencyController,
                      maxLength: SettingsProvider.maxCurrencySymbolLength,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(
                          SettingsProvider.maxCurrencySymbolLength,
                        ),
                      ],
                      onChanged: (_) {
                        if (_currencyError != null) {
                          setState(() => _currencyError = null);
                        }
                      },
                      decoration: InputDecoration(
                        labelText: 'Símbolo de Moneda',
                        hintText: 'Ej. \$ o €',
                        prefixIcon: const Icon(Icons.attach_money_rounded),
                        errorText: _currencyError,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _saveSettings,
                        icon: const Icon(Icons.save_rounded),
                        label: const Text('Guardar Preferencias'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Apariencia',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Selector<ThemeProvider, bool>(
                selector: (_, provider) => provider.isDarkMode,
                builder: (context, isDarkMode, _) {
                  return SwitchListTile(
                    title: const Text('Modo Oscuro'),
                    subtitle: const Text(
                      'Cambiar el tema visual de la aplicación',
                    ),
                    value: isDarkMode,
                    secondary: Icon(
                      isDarkMode
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                      color: colorScheme.primary,
                    ),
                    onChanged: (_) {
                      context.read<ThemeProvider>().toggleTheme();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
