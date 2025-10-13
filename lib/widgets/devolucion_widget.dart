import 'package:flutter/material.dart';

import 'package:tambo_admin/services/api_service.dart';
import 'package:tambo_admin/widgets/resumen_preparacion_widget.dart';
import '../providers/api_pedidos_provider.dart';
import '../models/pedido.dart';

class DevolucionWidget extends StatefulWidget {
  final Pedido pedido;
  final List<ProductoNoDisponible> productosNoDisponibles;
  final VoidCallback? onDevolucionCompletada;

  const DevolucionWidget({
    Key? key,
    required this.pedido,
    required this.productosNoDisponibles,
    this.onDevolucionCompletada,
  }) : super(key: key);

  @override
  _DevolucionWidgetState createState() => _DevolucionWidgetState();
}

class _DevolucionWidgetState extends State<DevolucionWidget> {
  final ApiPedidosProvider _apiPedidosProvider = ApiPedidosProvider();
  bool _procesandoDevolucion = false;

  double get _importeTotal {
    return widget.productosNoDisponibles.fold(
      0.0,
      (sum, producto) =>
          sum + ((producto.precio ?? 0.0) * (producto.cantidad ?? 0)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.money_off,
                  color: Colors.orange,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Devolución por productos no disponibles',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Lista de productos no disponibles
            Container(
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade200),
              ),
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Productos no disponibles:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...widget.productosNoDisponibles.map(
                    (producto) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${producto.nombre ?? 'Producto'} (x${producto.cantidad ?? 0})',
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                          Text(
                            '€${((producto.precio ?? 0.0) * (producto.cantidad ?? 0)).toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total a devolver:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.red.shade700,
                        ),
                      ),
                      Text(
                        '€${_importeTotal.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.red.shade700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Botón de procesar devolución
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _procesandoDevolucion ? null : _procesarDevolucion,
                icon: _procesandoDevolucion
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.payment),
                label: Text(
                  _procesandoDevolucion
                      ? 'Procesando devolución...'
                      : 'Procesar devolución',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'La devolución se procesará automáticamente y el importe será devuelto al método de pago original.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _procesarDevolucion() async {
    setState(() {
      _procesandoDevolucion = true;
    });

    try {
      // Convertir productos no disponibles al formato esperado
      final productosParaDevolucion = widget.productosNoDisponibles
          .map((producto) => {
                'id': producto.id,
                'nombre': producto.nombre,
                'cantidad': producto.cantidad,
                'precio': producto.precio,
              })
          .toList();

      // Convertir importe a formato entero (céntimos) para el servicio web
      // Ejemplo: 10.265 € -> 1026 (sin decimales)
      final importeEnCentimos = (_importeTotal * 100).round();

      final resultado = await _apiPedidosProvider.procesarDevolucion(
        pedidoId: widget.pedido.id,
        importeDevolucion: importeEnCentimos,
        // productos: productosParaDevolucion,
        motivo: 'Productos no disponibles durante la preparación',
      );

      if (resultado) {
        _mostrarDialogoExito({
          'importe_devuelto':
              (_importeTotal * 100).toInt(), // Convertir a céntimos
          'devolucion_id': null, // No tenemos ID específico del bool
        });
        widget.onDevolucionCompletada?.call();
      } else {
        _mostrarDialogoError('No se pudo procesar la devolución');
      }
    } catch (e) {
      String errorMessage = 'Error inesperado al procesar la devolución.';
      if (e is ApiException) {
        errorMessage = e.message;
      }
      _mostrarDialogoError(errorMessage);
    } finally {
      setState(() {
        _procesandoDevolucion = false;
      });
    }
  }

  void _mostrarDialogoExito(Map<String, dynamic> data) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.check_circle,
          color: Colors.green,
          size: 48,
        ),
        title: const Text('Devolución procesada'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('La devolución ha sido procesada correctamente.'),
            const SizedBox(height: 8),
            Text(
              'Importe devuelto: €${data['importe_devuelto'] != null ? (data['importe_devuelto'] / 100).toStringAsFixed(2) : _importeTotal.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            if (data['devolucion_id'] != null) ...[
              const SizedBox(height: 8),
              Text(
                'ID de devolución: ${data['devolucion_id']}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoError(String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.error,
          color: Colors.red,
          size: 48,
        ),
        title: const Text('Error en devolución'),
        content: Text(error),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }
}
