import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/pedido.dart';
import '../../theme/app_theme.dart';

class InfoPedidoWidget extends StatelessWidget {
  final Pedido pedido;

  const InfoPedidoWidget({
    super.key,
    required this.pedido,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pedido.cliente,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Text(
                      pedido.tipoEntregaTexto,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.getEstadoColor(pedido.estado),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  pedido.estadoTexto,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            pedido.fechaEntregaEstimada != null
                ? 'Entrega: ${DateFormat('dd/MM/yyyy HH:mm').format(pedido.fechaEntregaEstimada!)}'
                : 'Entrega: Sin fecha programada',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}