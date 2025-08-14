import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/pedido.dart';
import '../theme/app_theme.dart';

class PedidoCard extends StatelessWidget {
  final Pedido pedido;
  final VoidCallback onTap;
  final Function(String) onEstadoChanged;

  // Array con los estados y sus textos correspondientes
  static const Map<String, String> estadosTexto = {
    '1': 'En espera de Preparacion',
    '2': 'Servido',
    '3': 'Pendiente de Pago con Tarjeta',
    '4': 'Pago TPV correcto',
    '5': 'Pago TPV incorrecto',
    '6': 'Pago con tarjeta en domicilio'
  };

  const PedidoCard({
    super.key,
    required this.pedido,
    required this.onTap,
    required this.onEstadoChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con ID y estado
              Row(
                children: [
                  Expanded(
                    child: Text(
                      "Pedido: ${pedido.id}",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  _buildEstadoChip(),
                ],
              ),
              const SizedBox(height: 8),

              // Información del cliente
              Row(
                children: [
                  const Icon(Icons.person_outline, size: 16),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      pedido.cliente,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),

              // Tipo de entrega
              Row(
                children: [
                  Icon(
                    _getTipoEntregaIcon(),
                    size: 16,
                    color: AppTheme.getTipoEntregaColor(pedido.tipoEntrega),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    pedido.tipoEntregaTexto,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Fechas
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pedido',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                        ),
                        Text(
                          DateFormat('dd/MM HH:mm').format(pedido.fechaPedido ?? DateTime.now()),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Entrega',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                        ),
                        Text(
                          pedido.fechaEntregaEstimada != null
                              ? DateFormat('dd/MM HH:mm').format(pedido.fechaEntregaEstimada!)
                              : 'Sin fecha',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: _isUrgente() ? Colors.red : null,
                                    fontWeight:
                                        _isUrgente() ? FontWeight.bold : null,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Footer con productos y total
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.shopping_cart_outlined, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${pedido.productos.length} productos',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${pedido.resumen.total.toStringAsFixed(2)} €',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                  ),
                ],
              ),

              // Observaciones urgentes
              if (pedido.observacionesGenerales != null &&
                  (pedido.observacionesGenerales!
                          .toUpperCase()
                          .contains('URGENTE') ||
                      pedido.observacionesGenerales!
                          .toUpperCase()
                          .contains('IMPORTANTE'))) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.priority_high,
                          color: Colors.orange[700], size: 16),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          pedido.observacionesGenerales!,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.orange[700],
                                  ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Botones de acción rápida
              if (pedido.estado != 'entregado' &&
                  pedido.estado != 'cancelado') ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (pedido.estado == 'preparando') ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => onEstadoChanged('listo_recogida'),
                          icon: const Icon(Icons.check, size: 16),
                          label: const Text('Listo'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.green,
                            side: const BorderSide(color: Colors.green),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => onEstadoChanged('en_reparto'),
                          icon: const Icon(Icons.local_shipping, size: 16),
                          label: const Text('Enviar'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.blue,
                            side: const BorderSide(color: Colors.blue),
                          ),
                        ),
                      ),
                    ] else if (pedido.estado == 'en_reparto') ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => onEstadoChanged('entregado'),
                          icon: const Icon(Icons.check_circle, size: 16),
                          label: const Text('Entregado'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.green,
                            side: const BorderSide(color: Colors.green),
                          ),
                        ),
                      ),
                    ] else if (pedido.estado == 'listo_recogida') ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => onEstadoChanged('entregado'),
                          icon: const Icon(Icons.check_circle, size: 16),
                          label: const Text('Recogido'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.green,
                            side: const BorderSide(color: Colors.green),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // Método para obtener el texto del estado
  String _getEstadoTexto() {
    return estadosTexto[pedido.estado.toLowerCase()] ?? pedido.estado;
  }

  Widget _buildEstadoChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.getEstadoColor(pedido.estado),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        _getEstadoTexto(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  IconData _getTipoEntregaIcon() {
    switch (pedido.tipoEntrega.toLowerCase()) {
      case 'domicilio':
        return Icons.home_outlined;
      case 'recogida_tienda':
        return Icons.store_outlined;
      case 'domicilio_express':
        return Icons.flash_on_outlined;
      default:
        return Icons.local_shipping_outlined;
    }
  }

  bool _isUrgente() {
    if (pedido.fechaEntregaEstimada == null) return false;
    final ahora = DateTime.now();
    final diferencia = pedido.fechaEntregaEstimada!.difference(ahora);
    return diferencia.inHours < 2 &&
        (pedido.estado == 'preparando' || pedido.estado == 'en_reparto');
  }
}

// En los botones de acción, cambiar texto de "Ver Detalle" a "Preparar"
// Y cambiar el ícono de Icons.visibility a Icons.kitchen
