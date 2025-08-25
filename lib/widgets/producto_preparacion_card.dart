import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../models/pedido.dart';
import '../models/preparacion_estado.dart';
import '../theme/app_theme.dart';
import '../providers/api_pedidos_provider.dart';
import '../utils/permissions_helper.dart';
import 'preparacion_pedido/sustitucion_dialog_widget.dart'; // NUEVA IMPORTACIÓN

class ProductoPreparacionCard extends StatefulWidget {
  final Producto producto;
  final Function(String, String, {double? importeAfectado, String? comentario})?
      onEstadoChanged;
  final PreparacionEstado? estadoGuardado;
  final VoidCallback? onEscanear;
  final VoidCallback? onSustituir;

  const ProductoPreparacionCard({
    Key? key,
    required this.producto,
    this.onEstadoChanged,
    this.estadoGuardado,
    this.onEscanear,
    this.onSustituir,
  }) : super(key: key);

  @override
  State<ProductoPreparacionCard> createState() =>
      _ProductoPreparacionCardState();
}

class _ProductoPreparacionCardState extends State<ProductoPreparacionCard> {
  String _estadoActual = 'pendiente';
  double _importeAfectado = 0.0;
  String? _comentario;

  @override
  void initState() {
    super.initState();
    // Cargar estado guardado si existe
    if (widget.estadoGuardado != null) {
      _estadoActual = widget.estadoGuardado!.estado;
      _importeAfectado = widget.estadoGuardado!.importeAfectado;
      _comentario = widget.estadoGuardado!.comentario;
    } else {
      // Usar el estado actual del producto si no hay estado guardado
      _estadoActual = widget.producto.estadoPreparacion ?? 'pendiente';
    }
  }

  @override
  void didUpdateWidget(ProductoPreparacionCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Sincronizar estado local cuando el producto cambia desde el provider
    if (oldWidget.producto.estadoPreparacion !=
        widget.producto.estadoPreparacion) {
      setState(() {
        _estadoActual = widget.producto.estadoPreparacion ?? 'pendiente';
        // Resetear importe afectado si el estado cambió externamente
        if (_estadoActual != 'no_disponible') {
          _importeAfectado = 0.0;
        }
      });
    }
  }

  void _cambiarEstado(String nuevoEstado) {
    setState(() {
      _estadoActual = nuevoEstado;
      if (nuevoEstado == 'no_disponible') {
        _importeAfectado = widget.producto.subtotal;
      } else {
        _importeAfectado = 0.0;
      }
    });

    widget.onEstadoChanged?.call(
      widget.producto.id.toString(),
      nuevoEstado,
      importeAfectado: _importeAfectado,
      comentario: _comentario,
    );
  }

  void _mostrarDialogoNoDisponible() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Marcar como No Disponible'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
                'Producto: ${widget.producto.nombre ?? widget.producto.detalles}'),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Comentario (opcional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
              onChanged: (value) {
                _comentario = value.isEmpty ? null : value;
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _cambiarEstado('no_disponible');
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoSustitucion() {
    // Necesitamos obtener el pedido desde el contexto
    final provider = Provider.of<ApiPedidosProvider>(context, listen: false);

    // Buscar el pedido que contiene este producto
    Pedido? pedidoEncontrado;
    for (final pedido in provider.pedidos) {
      if (pedido.productos.any((p) => p.id == widget.producto.id)) {
        pedidoEncontrado = pedido;
        break;
      }
    }

    if (pedidoEncontrado != null) {
      // Usar la implementación completa del diálogo
      SustitucionDialogWidget.mostrar(
        context,
        provider,
        pedidoEncontrado,
        widget.producto,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: No se pudo encontrar el pedido'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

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
                        widget.producto.nombre ?? widget.producto.detalles,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  decoration: _estadoActual == 'despachado' ||
                                          _estadoActual == 'sustituido'
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                      ),
                      Text(
                        '${widget.producto.marca} - ${widget.producto.cantidadTexto}',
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
                        'SKU: ${widget.producto.sku}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontFamily: 'monospace',
                            ),
                      ),
                      if (widget.producto.fechaCaducidad != null)
                        Text(
                          'Caducidad: ${widget.producto.fechaCaducidad}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                Text(
                  '${widget.producto.subtotal.toStringAsFixed(2)} €',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                ),
              ],
            ),

            // Observaciones del producto
            if (widget.producto.observaciones != null) ...[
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
                        widget.producto.observaciones!,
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
            if (_estadoActual == 'sustituido') ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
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
                            color: Colors.blue[700], size: 18),
                        const SizedBox(width: 8),
                        Text(
                          'PRODUCTO SUSTITUIDO',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.blue[700],
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.blue[700],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'FINAL',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.blue[300]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.arrow_forward,
                                  color: Colors.blue[600], size: 16),
                              const SizedBox(width: 6),
                              Text(
                                'Sustituido por:',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.blue[800],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          if (widget.producto.productoSustitutoNombre !=
                              null) ...[
                            Text(
                              widget.producto.productoSustitutoNombre!,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue[800],
                                  ),
                            ),
                          ],
                          if (widget.producto.productoSustitutoSku != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              'SKU: ${widget.producto.productoSustitutoSku}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Colors.blue[600],
                                    fontFamily: 'monospace',
                                  ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (widget.producto.observacionesPreparacion != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Observaciones: ${widget.producto.observacionesPreparacion}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.blue[600],
                              fontStyle: FontStyle.italic,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
            ],

            // Comentarios de no disponible
            if (_estadoActual == 'no_disponible' && _comentario != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.red[700], size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _comentario!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.red[700],
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Información de escaneo
            if (widget.producto.fechaEscaneo != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.qr_code_scanner,
                      size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    'Escaneado: ${DateFormat('dd/MM HH:mm').format(widget.producto.fechaEscaneo!)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            ],

            // Botones de acción
            if (_estadoActual == 'pendiente') ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: widget.onEscanear,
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
                      onPressed: () => _cambiarEstado('despachado'),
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
                      onPressed: _mostrarDialogoSustitucion,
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
                      onPressed: _mostrarDialogoNoDisponible,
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

    switch (_estadoActual) {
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

    switch (_estadoActual) {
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
