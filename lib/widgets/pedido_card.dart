import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/pedido.dart';
import '../theme/app_theme.dart';
import '../providers/api_pedidos_provider.dart';

class PedidoCard extends StatefulWidget {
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
    '6': 'Pago con tarjeta en domicilio',
    '7': 'En preración'
  };

  const PedidoCard({
    super.key,
    required this.pedido,
    required this.onTap,
    required this.onEstadoChanged,
  });

  @override
  State<PedidoCard> createState() => _PedidoCardState();
}

class _PedidoCardState extends State<PedidoCard> {
  Map<String, dynamic>? _progresoPreparacion;
  bool _isLoadingProgreso = false;

  @override
  void initState() {
    super.initState();
    _cargarProgresoPreparacion();
  }

  Future<void> _cargarProgresoPreparacion() async {
    // Corregir la condición para usar los estados reales
    if (widget.pedido.estado == '1' || // En espera de Preparacion
        widget.pedido.estado == 'preparando') {
      setState(() {
        _isLoadingProgreso = true;
      });

      try {
        final provider = context.read<ApiPedidosProvider>();
        final progreso =
            await provider.calcularProgresoPreparacion(widget.pedido.id);

        if (mounted) {
          setState(() {
            _progresoPreparacion = progreso;
            _isLoadingProgreso = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _isLoadingProgreso = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final estaParcialmentePreparado =
        _progresoPreparacion?['estaParcialmentePreparado'] ?? false;

    return Card(
      elevation: estaParcialmentePreparado ? 4 : 1,
      child: Container(
        decoration: estaParcialmentePreparado
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.orange,
                  width: 2,
                ),
              )
            : null,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header con ID, estado y progreso
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Text(
                            "Pedido: ${widget.pedido.id}",
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          if (estaParcialmentePreparado) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.orange,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.hourglass_bottom,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    //_buildEstadoChip(),
                  ],
                ),

                // Mostrar progreso de preparación si está parcialmente preparado
                // En la sección donde se muestra el progreso, cambiar:
                if (estaParcialmentePreparado &&
                    _progresoPreparacion != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange[200]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              // Agregar Expanded para evitar overflow
                              child: Text(
                                'Progreso: ${_progresoPreparacion!['productosPreparados']}/${_progresoPreparacion!['totalProductos']}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.orange,
                                ),
                              ),
                            ),
                            if (_progresoPreparacion!['productosServidos'] > 0)
                              Flexible(
                                // Cambiar a Flexible para evitar overflow
                                child: Text(
                                  'Servidos: ${_progresoPreparacion!['productosServidos']}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(
                          value: _progresoPreparacion!['progreso'],
                          backgroundColor: Colors.orange[100],
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.orange),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 8),

                // Información del cliente
                Row(
                  children: [
                    const Icon(Icons.person_outline, size: 16),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        widget.pedido.cliente,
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
                      color: AppTheme.getTipoEntregaColor(
                          widget.pedido.tipoEntrega),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.pedido.tipoEntregaTexto,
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
                            DateFormat('dd/MM HH:mm').format(
                                widget.pedido.fechaPedido ?? DateTime.now()),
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
                            widget.pedido.fechaEntregaEstimada != null
                                ? DateFormat('dd/MM HH:mm')
                                    .format(widget.pedido.fechaEntregaEstimada!)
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
                            '${widget.pedido.resumen.totalProductos} productos',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${widget.pedido.resumen.total.toStringAsFixed(2)} €',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                    ),
                  ],
                ),

                // Observaciones urgentes
                if (widget.pedido.observacionesGenerales != null &&
                    (widget.pedido.observacionesGenerales!
                            .toUpperCase()
                            .contains('URGENTE') ||
                        widget.pedido.observacionesGenerales!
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
                            widget.pedido.observacionesGenerales!,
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
                if (widget.pedido.estado != 'entregado' &&
                    widget.pedido.estado != 'cancelado') ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (widget.pedido.estado == 'preparando') ...[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                widget.onEstadoChanged('listo_recogida'),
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
                            onPressed: () =>
                                widget.onEstadoChanged('en_reparto'),
                            icon: const Icon(Icons.local_shipping, size: 16),
                            label: const Text('Enviar'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.blue,
                              side: const BorderSide(color: Colors.blue),
                            ),
                          ),
                        ),
                      ] else if (widget.pedido.estado == 'en_reparto') ...[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                widget.onEstadoChanged('entregado'),
                            icon: const Icon(Icons.check_circle, size: 16),
                            label: const Text('Entregado'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.green,
                              side: const BorderSide(color: Colors.green),
                            ),
                          ),
                        ),
                      ] else if (widget.pedido.estado == 'listo_recogida') ...[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                widget.onEstadoChanged('entregado'),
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
      ),
    );
  }

  // Método para obtener el texto del estado
  String _getEstadoTexto() {
    return PedidoCard.estadosTexto[widget.pedido.estado.toLowerCase()] ??
        widget.pedido.estado;
  }

  Widget _buildEstadoChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.getEstadoColor(widget.pedido.estado),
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
    switch (widget.pedido.tipoEntrega.toLowerCase()) {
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
    if (widget.pedido.fechaEntregaEstimada == null) return false;
    final ahora = DateTime.now();
    final diferencia = widget.pedido.fechaEntregaEstimada!.difference(ahora);
    return diferencia.inHours < 2 &&
        (widget.pedido.estado == 'preparando' ||
            widget.pedido.estado == 'en_reparto');
  }
}
