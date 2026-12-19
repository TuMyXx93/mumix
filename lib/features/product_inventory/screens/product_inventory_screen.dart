import 'package:flutter/material.dart';
import '../../../core/widgets/feature_placeholder_scaffold.dart';

class ProductInventoryScreen extends StatelessWidget {
  const ProductInventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholderScaffold(
      title: 'Inventario de Productos',
      icon: Icons.inventory,
      description: 'Modulo en evolucion. Muy pronto tendras gestion completa de stock.',
    );
  }
}
