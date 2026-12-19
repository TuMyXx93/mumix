import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _taxController;
  late TextEditingController _currencyController;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsProvider>();
    _taxController = TextEditingController(text: settings.defaultTax.toString());
    _currencyController = TextEditingController(text: settings.currencySymbol);
  }

  @override
  void dispose() {
    _taxController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  void _saveSettings() {
    final settings = context.read<SettingsProvider>();
    final parsedTax = double.tryParse(_taxController.text);
    if (parsedTax != null && parsedTax >= 0) {
      settings.setDefaultTax(parsedTax);
    }
    if (_currencyController.text.trim().isNotEmpty) {
      settings.setCurrencySymbol(_currencyController.text.trim());
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Configuración guardada')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
      ),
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
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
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
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Impuesto por defecto (%)',
                        hintText: 'Ej. 19.0',
                        prefixIcon: Icon(Icons.percent_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _currencyController,
                      decoration: const InputDecoration(
                        labelText: 'Símbolo de Moneda',
                        hintText: 'Ej. \$ o €',
                        prefixIcon: Icon(Icons.attach_money_rounded),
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
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Card(
              clipBehavior: Clip.antiAlias,
              child: SwitchListTile(
                title: const Text('Modo Oscuro'),
                subtitle: const Text('Cambiar el tema visual de la aplicación'),
                value: themeProvider.isDarkMode,
                secondary: Icon(
                  themeProvider.isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  color: colorScheme.primary,
                ),
                onChanged: (value) {
                  themeProvider.toggleTheme();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
