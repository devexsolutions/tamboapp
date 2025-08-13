import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/pedido.dart';
import '../theme/app_theme.dart';

class ProductoPreparacionCard extends StatelessWidget {
  final Producto producto;
  final VoidCallback onEscanear;
  final VoidCallback onMarcarDespachado;
  final VoidCallback onMarcarNoDisponible;
  final VoidCallback onSustituir;

  const ProductoPreparacionCard({
    super.key,
    required this.producto,
    required this.onEscanear,
    required this.onMarcarDespachado,
    required this.onMarcarNoDisponible,
    required this.onSustituir,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header con estado
            Row(
              children: [
                _buildEstadoIcon(),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        producto.nombre ?? producto.detalles,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  decoration: producto.estaDespachado ||
                                          producto.estaSustituido
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                      ),
                      Text(
                        '${producto.marca} - ${producto.cantidadTexto}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                _buildEstadoChip(),
              ],
            ),

            // Información adicional
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SKU: ${producto.sku}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontFamily: 'monospace',
                            ),
                      ),
                      if (producto.fechaCaducidad != null)
                        Text(
                          'Caducidad: ${producto.fechaCaducidad}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                Text(
                  '${producto.subtotal.toStringAsFixed(2)} €',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                ),
              ],
            ),

            // Observaciones del producto
            if (producto.observaciones != null) ...[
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
                    Icon(Icons.info_outline,
                        color: Colors.orange[700], size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        producto.observaciones!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.orange[700],
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Información de sustitución
            if (producto.estaSustituido) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.swap_horiz,
                            color: Colors.blue[700], size: 16),
                        const SizedBox(width: 8),
                        Text(
                          'Sustituido por:',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.blue[700],
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      producto.productoSustitutoNombre ?? 'Producto sustituto',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.blue[700],
                          ),
                    ),
                    if (producto.productoSustitutoSku != null)
                      Text(
                        'SKU: ${producto.productoSustitutoSku}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.blue[700],
                              fontFamily: 'monospace',
                            ),
                      ),
                  ],
                ),
              ),
            ],

            // Observaciones de preparación
            if (producto.observacionesPreparacion != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.note_outlined,
                        color: Colors.grey[600], size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        producto.observacionesPreparacion!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Información de escaneo
            if (producto.fechaEscaneo != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.qr_code_scanner,
                      size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    'Escaneado: ${DateFormat('dd/MM HH:mm').format(producto.fechaEscaneo!)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            ],

            // Botones de acción
            if (producto.estaPendiente) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onEscanear,
                      icon: const Icon(Icons.qr_code_scanner, size: 16),
                      label: const Text('Escanear'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.primaryColor,
                        side: BorderSide(color: AppTheme.primaryColor),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onMarcarDespachado,
                      icon: const Icon(Icons.check, size: 16),
                      label: const Text('Marcar'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.successColor,
                        side: BorderSide(color: AppTheme.successColor),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onSustituir,
                      icon: const Icon(Icons.swap_horiz, size: 16),
                      label: const Text('Sustituir'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.warningColor,
                        side: BorderSide(color: AppTheme.warningColor),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onMarcarNoDisponible,
                      icon: const Icon(Icons.close, size: 16),
                      label: const Text('No disponible'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.errorColor,
                        side: BorderSide(color: AppTheme.errorColor),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEstadoIcon() {
    IconData icon;
    Color color;

    switch (producto.estadoPreparacion) {
      case 'despachado':
        icon = Icons.check_circle;
        color = AppTheme.successColor;
        break;
      case 'sustituido':
        icon = Icons.swap_horiz;
        color = AppTheme.warningColor;
        break;
      case 'no_disponible':
        icon = Icons.cancel;
        color = AppTheme.errorColor;
        break;
      default:
        icon = Icons.radio_button_unchecked;
        color = Colors.grey;
    }

    return Icon(icon, color: color, size: 24);
  }

  Widget _buildEstadoChip() {
    String texto;
    Color color;

    switch (producto.estadoPreparacion) {
      case 'despachado':
        texto = 'Despachado';
        color = AppTheme.successColor;
        break;
      case 'sustituido':
        texto = 'Sustituido';
        color = AppTheme.warningColor;
        break;
      case 'no_disponible':
        texto = 'No disponible';
        color = AppTheme.errorColor;
        break;
      default:
        texto = 'Pendiente';
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        texto,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
