import 'package:flutter/material.dart';
import '../../../core/widgets/feature_placeholder_scaffold.dart';

class SalesHistoryScreen extends StatelessWidget {
  const SalesHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholderScaffold(
      title: 'Historial de Ventas',
      icon: Icons.history,
      description:
          'Módulo en evolución. Aquí verás trazabilidad y métricas de ventas.',
    );
  }
}
