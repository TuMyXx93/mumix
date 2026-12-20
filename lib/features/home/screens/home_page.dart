import 'package:flutter/material.dart';
import '../../../core/config/feature_flags.dart';
import '../../calculator/screens/calculator_screen.dart';
import '../../discount_calculator/screens/discount_calculator_screen.dart';
import '../../product_inventory/screens/product_inventory_screen.dart';
import '../../sales_history/screens/sales_history_screen.dart';
import '../../sales_price_calculator/screens/sales_price_calculator_screen.dart';
import '../../settings/screens/settings_screen.dart';

class _DashboardItem {
  const _DashboardItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.builder,
    this.isBeta = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final WidgetBuilder builder;
  final bool isBeta;
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({
    super.key,
    this.title = 'Numix',
    this.enableBetaModules = FeatureFlags.enableBetaModules,
  });

  final String title;
  final bool enableBetaModules;

  static Widget _calculatorBuilder(BuildContext _) => const CalculatorScreen();
  static Widget _discountBuilder(BuildContext _) =>
      const DiscountCalculatorScreen();
  static Widget _salesPriceBuilder(BuildContext _) =>
      const SalesPriceCalculatorScreen();
  static Widget _inventoryBuilder(BuildContext _) =>
      const ProductInventoryScreen();
  static Widget _historyBuilder(BuildContext _) => const SalesHistoryScreen();

  static const List<_DashboardItem> _allItems = [
    _DashboardItem(
      title: 'Calculadora Estándar',
      subtitle: 'Cálculos matemáticos básicos y expresiones',
      icon: Icons.calculate_rounded,
      builder: _calculatorBuilder,
    ),
    _DashboardItem(
      title: 'Calculadora de Descuentos',
      subtitle: 'Descuentos porcentuales, fijos e impuestos',
      icon: Icons.discount_rounded,
      builder: _discountBuilder,
    ),
    _DashboardItem(
      title: 'Calculadora de Precios',
      subtitle: 'Markup, margen bruto e impuestos',
      icon: Icons.price_change_rounded,
      builder: _salesPriceBuilder,
    ),
    _DashboardItem(
      title: 'Inventario de Productos',
      subtitle: 'Consulta y seguimiento de inventario',
      icon: Icons.inventory_2_rounded,
      builder: _inventoryBuilder,
      isBeta: true,
    ),
    _DashboardItem(
      title: 'Historial de Ventas',
      subtitle: 'Registros y trazabilidad comercial',
      icon: Icons.history_rounded,
      builder: _historyBuilder,
      isBeta: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final menuItems = enableBetaModules
        ? _allItems
        : _allItems.where((item) => !item.isBeta).toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: 'Configuración',
            icon: const Icon(Icons.settings_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final crossAxisCount = constraints.maxWidth >= 600 ? 2 : 1;
                final textScale = MediaQuery.textScalerOf(
                  context,
                ).scale(1.0).clamp(1.0, 3.0);
                final mainAxisExtent = 124.0 + ((textScale - 1.0) * 68.0);

                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Panel principal',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Accede rápido a tus herramientas comerciales.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      sliver: SliverGrid.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          mainAxisExtent: mainAxisExtent,
                        ),
                        itemCount: menuItems.length,
                        itemBuilder: (context, index) {
                          final item = menuItems[index];
                          return _DashboardMenuCard(
                            title: item.title,
                            subtitle: item.subtitle,
                            icon: item.icon,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: item.builder),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardMenuCard extends StatefulWidget {
  const _DashboardMenuCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_DashboardMenuCard> createState() => _DashboardMenuCardState();
}

class _DashboardMenuCardState extends State<_DashboardMenuCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 150),
        scale: _hovered ? 1.01 : 1.0,
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      widget.icon,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Flexible(
                          child: Text(
                            widget.subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
