import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/pedido.dart';
import '../../theme/app_theme.dart';

class InfoPedidoWidget extends StatelessWidget {
  final Pedido pedido;
  final Function(BuildContext, Pedido)? onProcesarReembolso;

  const InfoPedidoWidget({
    super.key,
    required this.pedido,
    this.onProcesarReembolso,
  });

  // Método para calcular descuentos por productos no disponibles
  double _calcularDescuentoNoDisponibles() {
    return pedido.productos
        .where((p) => p.estadoPreparacion == 'no_disponible')
        .fold(0.0, (sum, producto) => sum + producto.subtotal);
  }

  // Método para calcular diferencias por sustituciones
  double _calcularDiferenciaSustituciones() {
    double diferencia = 0.0;
    print('🔍 [DEBUG] Calculando diferencias por sustituciones...');

    for (final producto in pedido.productos) {
      /* print('   - Producto: ${producto.detalles}');
      print('   - Estado: ${producto.estadoPreparacion}');
      print('   - Sustituto ID: ${producto.productoSustitutoId}');
      print('   - Sustituto Precio: ${producto.productoSustitutoPrecio}');
      print('   - Cantidad: ${producto.cantidad}');
      print('   - Subtotal original: ${producto.subtotal}');*/

      if (producto.estadoPreparacion == 'sustituido' &&
          producto.productoSustitutoId != null &&
          producto.productoSustitutoPrecio != null) {
        // CORREGIR: Convertir el precio del sustituto de String a double
        final precioSustitutoUnitario =
            double.tryParse(producto.productoSustitutoPrecio!) ?? 0.0;
        final precioSustitutoTotal =
            precioSustitutoUnitario * producto.cantidad;
        final precioOriginalTotal = producto.subtotal;

        /* print('   - Precio sustituto unitario: $precioSustitutoUnitario');
        print('   - Precio sustituto total: $precioSustitutoTotal');
        print('   - Precio original total: $precioOriginalTotal');
*/
        // Calcular diferencia de precio (sustituto - original)
        final diferenciaProducto = precioSustitutoTotal - precioOriginalTotal;
        print('   - Diferencia producto: $diferenciaProducto');
        diferencia += diferenciaProducto;
      }
      // print('   ---');
    }

    print('🔍 [DEBUG] Diferencia total sustituciones: $diferencia');
    return diferencia;
  }

  // Método para calcular el total calculado
  double _calcularTotalCalculado() {
    final descuentoNoDisponibles = _calcularDescuentoNoDisponibles();
    final diferenciaSustituciones = _calcularDiferenciaSustituciones();
    return pedido.resumen.total -
        descuentoNoDisponibles +
        diferenciaSustituciones;
  }

  @override
  Widget build(BuildContext context) {
    final descuentoNoDisponibles = _calcularDescuentoNoDisponibles();
    final diferenciaSustituciones = _calcularDiferenciaSustituciones();
    final totalDescuentos = descuentoNoDisponibles +
        (diferenciaSustituciones < 0 ? diferenciaSustituciones.abs() : 0);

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
          /* Text(
            pedido.fechaEntregaEstimada != null
                ? 'Entrega: ${pedido.franja}'
                : 'Entrega: Sin fecha programada',
            style: Theme.of(context).textTheme.bodySmall,
          ),*/

          // Nueva sección: Información del pedido
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 8),

          // Total del pedido
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.receipt_outlined,
                      size: 16, color: Colors.green),
                  const SizedBox(width: 4),
                  Text(
                    'Total del pedido:',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ),
              Text(
                '€${pedido.resumen.total.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.green[700],
                    ),
              ),
            ],
          ),

          // Descuentos por productos no disponibles
          if (descuentoNoDisponibles > 0) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.remove_circle_outline,
                        size: 16, color: Colors.red),
                    const SizedBox(width: 4),
                    Text(
                      'Descuento (no disponibles):',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                Text(
                  '-€${descuentoNoDisponibles.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.red[700],
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
          ],

          // Diferencias por sustituciones
          if (diferenciaSustituciones != 0) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      diferenciaSustituciones > 0
                          ? Icons.add_circle_outline
                          : Icons.remove_circle_outline,
                      size: 16,
                      color: diferenciaSustituciones > 0
                          ? Colors.orange
                          : Colors.blue,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Diferencia (sustituciones):',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                Text(
                  '${diferenciaSustituciones > 0 ? '+' : ''}€${diferenciaSustituciones.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: diferenciaSustituciones > 0
                            ? Colors.orange[700]
                            : Colors.blue[700],
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
          ],

          // Total de descuentos (si hay)
          if (totalDescuentos > 0) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total descuentos:',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  Text(
                    '-€${totalDescuentos.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.red[700],
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (pedido.productos.any((p) => p.noEstaDisponible))
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onProcesarReembolso != null 
                    ? () => onProcesarReembolso!(context, pedido)
                    : null,
                icon: const Icon(Icons.money),
                label: const Text('Procesar reembolso'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
