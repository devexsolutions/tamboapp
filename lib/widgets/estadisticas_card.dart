import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/api_pedidos_provider.dart';
import '../providers/api_estadisticas_provider.dart';
import '../theme/app_theme.dart';

class EstadisticasCard extends StatelessWidget {
  const EstadisticasCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isWeb = MediaQuery.of(context).size.width > 600;

    return Consumer2<ApiPedidosProvider, ApiEstadisticasProvider>(
      builder: (context, pedidosProvider, estadisticasProvider, child) {
        return Container(
          constraints: isWeb ? const BoxConstraints(maxWidth: 1200) : null,
          margin: const EdgeInsets.all(16),
          child: isWeb
              ? _buildWebLayout(context, pedidosProvider, estadisticasProvider)
              : _buildMobileLayout(context, pedidosProvider, estadisticasProvider),
        );
      },
    );
  }

  Widget _buildWebLayout(BuildContext context, ApiPedidosProvider pedidosProvider, ApiEstadisticasProvider estadisticasProvider) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        SizedBox(
          width: 280,
          child: _buildEstadisticaItem(
            context,
            'Total Pedidos',
            pedidosProvider.pedidos.length.toString(),
            Icons.receipt_long,
            AppTheme.primaryColor,
          ),
        ),
        SizedBox(
          width: 280,
          child: _buildEstadisticaItem(
            context,
            'Ventas Hoy',
            '${estadisticasProvider.ingresosHoy.toStringAsFixed(0)} €',
            Icons.euro,
            AppTheme.successColor,
          ),
        ),
        SizedBox(
          width: 280,
          child: _buildEstadisticaItem(
            context,
            'Preparando',
            pedidosProvider.obtenerPedidosPorEstado('preparando').length.toString(),
            Icons.kitchen,
            AppTheme.warningColor,
          ),
        ),
        SizedBox(
          width: 280,
          child: _buildEstadisticaItem(
            context,
            'En Reparto',
            pedidosProvider.obtenerPedidosPorEstado('en_reparto').length.toString(),
            Icons.local_shipping,
            AppTheme.infoColor,
          ),
        ),
        SizedBox(
          width: 280,
          child: _buildEstadisticaItem(
            context,
            'Listos',
            pedidosProvider.obtenerPedidosPorEstado('listo_recogida').length.toString(),
            Icons.check_circle_outline,
            AppTheme.successColor,
          ),
        ),
        SizedBox(
          width: 280,
          child: _buildEstadisticaItem(
            context,
            'Urgentes',
            pedidosProvider.pedidosUrgentes.length.toString(),
            Icons.priority_high,
            pedidosProvider.pedidosUrgentes.isNotEmpty
                ? AppTheme.errorColor
                : Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(BuildContext context, ApiPedidosProvider pedidosProvider, ApiEstadisticasProvider estadisticasProvider) {
    return Column(
      children: [
        // Estadísticas principales
        Row(
          children: [
            Expanded(
              child: _buildEstadisticaItem(
                context,
                'Total Pedidos',
                pedidosProvider.pedidos.length.toString(),
                Icons.receipt_long,
                AppTheme.primaryColor,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildEstadisticaItem(
                context,
                'Ventas Hoy',
                '${estadisticasProvider.ingresosHoy.toStringAsFixed(0)} €',
                Icons.euro,
                AppTheme.successColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Estadísticas por estado
        Row(
          children: [
            Expanded(
              child: _buildEstadisticaItem(
                context,
                'Preparando',
                pedidosProvider.obtenerPedidosPorEstado('preparando').length.toString(),
                Icons.kitchen,
                AppTheme.warningColor,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildEstadisticaItem(
                context,
                'En Reparto',
                pedidosProvider.obtenerPedidosPorEstado('en_reparto').length.toString(),
                Icons.local_shipping,
                AppTheme.infoColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Estadísticas adicionales
        Row(
          children: [
            Expanded(
              child: _buildEstadisticaItem(
                context,
                'Listos',
                pedidosProvider.obtenerPedidosPorEstado('listo_recogida').length.toString(),
                Icons.check_circle_outline,
                AppTheme.successColor,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildEstadisticaItem(
                context,
                'Urgentes',
                pedidosProvider.pedidosUrgentes.length.toString(),
                Icons.priority_high,
                pedidosProvider.pedidosUrgentes.isNotEmpty
                    ? AppTheme.errorColor
                    : Colors.grey,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEstadisticaItem(
    BuildContext context,
    String titulo,
    String valor,
    IconData icono,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icono,
                  color: color,
                  size: 20,
                ),
              ),
              const Spacer(),
              Text(
                valor,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            titulo,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}
