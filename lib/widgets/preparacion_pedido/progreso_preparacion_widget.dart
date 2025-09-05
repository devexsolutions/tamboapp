import 'package:flutter/material.dart';
import '../../models/pedido.dart';
import '../../theme/app_theme.dart';

class ProgresoPreparacionWidget extends StatelessWidget {
  final Pedido pedido;

  const ProgresoPreparacionWidget({
    super.key,
    required this.pedido,
  });

  @override
  Widget build(BuildContext context) {
    final totalProductos = pedido.productos.length;

    // Productos servidos (despachados o sustituidos)
    final productosServidos = pedido.productos
        .where((p) => p.estaDespachado || p.estaSustituido)
        .length;

    // Productos no disponibles
    final productosNoDisponibles =
        pedido.productos.where((p) => p.noEstaDisponible).length;

    // Total procesados (servidos + no disponibles)
    final productosProcesados = productosServidos + productosNoDisponibles;

    final progreso =
        totalProductos > 0 ? productosProcesados / totalProductos : 0.0;

    // Determinar el estado del pedido
    final bool pedidoCompleto = productosProcesados == totalProductos;
    final bool parcialmenteServido =
        pedidoCompleto && productosNoDisponibles > 0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progreso de preparación',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$productosProcesados/$totalProductos',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: parcialmenteServido
                              ? AppTheme.warningColor
                              : pedidoCompleto
                                  ? AppTheme.successColor
                                  : AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  if (parcialmenteServido)
                    Text(
                      'Servidos: $productosServidos',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                            fontSize: 10,
                          ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Stack(
            children: [
              // Barra de progreso principal
              LinearProgressIndicator(
                value: progreso,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(
                  parcialmenteServido
                      ? AppTheme.warningColor
                      : pedidoCompleto
                          ? AppTheme.successColor
                          : AppTheme.primaryColor,
                ),
              ),
              // Indicador adicional para productos servidos si hay no disponibles
              if (parcialmenteServido && productosServidos > 0)
                LinearProgressIndicator(
                  value: productosServidos / totalProductos,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.successColor.withOpacity(0.7),
                  ),
                ),
            ],
          ),

          // Leyenda explicativa si hay productos no disponibles
          if (parcialmenteServido) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppTheme.successColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'Servidos ($productosServidos)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(width: 12),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppTheme.errorColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'No disponibles ($productosNoDisponibles)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}