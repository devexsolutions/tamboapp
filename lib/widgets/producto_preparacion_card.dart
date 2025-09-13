import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pedido.dart';
import '../models/preparacion_estado.dart';
import '../theme/app_theme.dart';
import '../providers/api_pedidos_provider.dart';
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

  void _mostrarDialogoReedicion() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reeditar producto'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Estado actual: $_estadoActual'),
            const SizedBox(height: 16),
            const Text('¿Qué acción deseas realizar?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _cambiarEstado('pendiente');
            },
            child: const Text('Volver a pendiente'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _mostrarOpcionesEstado();
            },
            child: const Text('Cambiar estado'),
          ),
        ],
      ),
    );
  }

  void _mostrarOpcionesEstado() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Seleccionar nuevo estado'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading:
                  const Icon(Icons.check_circle, color: AppTheme.successColor),
              title: const Text('Despachado'),
              onTap: () {
                Navigator.pop(context);
                _cambiarEstado('despachado');
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.swap_horiz, color: AppTheme.warningColor),
              title: const Text('Sustituir'),
              onTap: () {
                Navigator.pop(context);
                _mostrarDialogoSustitucion();
              },
            ),
            ListTile(
              leading: const Icon(Icons.cancel, color: AppTheme.errorColor),
              title: const Text('No disponible'),
              onTap: () {
                Navigator.pop(context);
                _mostrarDialogoNoDisponible();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    // Priorizar el estado del backend si no es 'pendiente'
    final estadoBackend = widget.producto.estadoPreparacion ?? 'pendiente';

    if (estadoBackend != 'pendiente') {
      // Si el backend tiene un estado específico (sustituido, no_disponible, etc.), usarlo
      _estadoActual = estadoBackend;
      _importeAfectado = 0.0; // Reset importe afectado
      _comentario = null;
    } else if (widget.estadoGuardado != null) {
      // Solo usar estado guardado si el backend está en 'pendiente'
      _estadoActual = widget.estadoGuardado!.estado;
      _importeAfectado = widget.estadoGuardado!.importeAfectado;
      _comentario = widget.estadoGuardado!.comentario;
    } else {
      // Estado por defecto
      _estadoActual = 'pendiente';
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
      widget.producto.idProducto.toString(), // Cambiado de id a idProducto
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
                      /* Text(
                        '${widget.producto.marca} - ${widget.producto.cantidadTexto}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),*/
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
                        'SKU: ${widget.producto.referencia}',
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

            // Mostrar acción de compra basada en el valor
            if (widget.producto.accionCompra == 0 ||
                widget.producto.accionCompra == 1) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: widget.producto.accionCompra == 0
                      ? Colors.blue[50]
                      : Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: widget.producto.accionCompra == 0
                          ? Colors.blue[200]!
                          : Colors.red[200]!),
                ),
                child: Row(
                  children: [
                    Icon(
                        widget.producto.accionCompra == 0
                            ? Icons.swap_horiz
                            : Icons.block,
                        color: widget.producto.accionCompra == 0
                            ? Colors.blue[700]
                            : Colors.red[700],
                        size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.producto.accionCompra == 0
                            ? 'Sustituir por similar'
                            : 'No Servir',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: widget.producto.accionCompra == 0
                                  ? Colors.blue[700]
                                  : Colors.red[700],
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Información de sustitución
            if (widget.producto.estadoPreparacion == 'sustituido') ...[
              Builder(
                builder: (context) {
                  // Agregar logs de depuración
                  print('DEBUG: Producto sustituido detectado');
                  print(
                      'DEBUG: productoSustitutoId: ${widget.producto.productoSustitutoId}');
                  print(
                      'DEBUG: productoSustitutoNombre: ${widget.producto.productoSustitutoNombre}');
                  print(
                      'DEBUG: productoSustitutoSku: ${widget.producto.productoSustitutoSku}');

                  return Container(
                    margin: const EdgeInsets.only(top: 8),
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
                                color: Colors.blue[700], size: 18),
                            const SizedBox(width: 8),
                            Text(
                              'PRODUCTO SUSTITUIDO',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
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
                              child: const Text(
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
                              // Debug: Agregar logs para verificar los valores
                              Builder(
                                builder: (context) {
                                  print('=== DEBUG PRODUCTO SUSTITUTO ===');
                                  print(
                                      'ID Producto: ${widget.producto.idProducto}');
                                  print(
                                      'Estado: ${widget.producto.estadoPreparacion}');
                                  print(
                                      'Sustituto ID: ${widget.producto.productoSustitutoId}');
                                  print(
                                      'Sustituto Nombre: "${widget.producto.productoSustitutoNombre}"');
                                  print(
                                      'Sustituto SKU: "${widget.producto.productoSustitutoSku}"');
                                  print(
                                      'Nombre es null: ${widget.producto.productoSustitutoNombre == null}');
                                  print(
                                      'Nombre está vacío: ${widget.producto.productoSustitutoNombre?.isEmpty}');
                                  print('================================');
                                  return const SizedBox.shrink();
                                },
                              ),
                              // Mostrar información del producto sustituto o mensaje de debug
                              if (widget.producto.productoSustitutoNombre !=
                                      null &&
                                  widget.producto.productoSustitutoNombre!
                                      .isNotEmpty) ...[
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
                              if (widget.producto.productoSustitutoNombre ==
                                      null ||
                                  widget.producto.productoSustitutoNombre!
                                      .isEmpty) ...[
                                Text(
                                  'DEBUG: Nombre="${widget.producto.productoSustitutoNombre}" (null=${widget.producto.productoSustitutoNombre == null}, empty=${widget.producto.productoSustitutoNombre?.isEmpty})',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Colors.red[600],
                                        fontStyle: FontStyle.italic,
                                      ),
                                ),
                              ],
                              if (widget.producto.productoSustitutoSku !=
                                      null &&
                                  widget.producto.productoSustitutoSku!
                                      .isNotEmpty) ...[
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
                              if (widget.producto.productoSustitutoSku ==
                                      null ||
                                  widget.producto.productoSustitutoSku!
                                      .isEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  'DEBUG: SKU="${widget.producto.productoSustitutoSku}" (null=${widget.producto.productoSustitutoSku == null}, empty=${widget.producto.productoSustitutoSku?.isEmpty})',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Colors.red[600],
                                        fontStyle: FontStyle.italic,
                                      ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (widget.producto.observacionesPreparacion !=
                            null) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Observaciones: ${widget.producto.observacionesPreparacion}',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.blue[600],
                                      fontStyle: FontStyle.italic,
                                    ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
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
              /*Row(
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
              ),*/
            ],

            // Botones de acción
            if (_estadoActual == 'pendiente') ...[
              const SizedBox(height: 12),
              // Primera fila: Marcar y Sustituir en dos columnas
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _cambiarEstado('despachado'),
                      icon: const Icon(Icons.check, size: 16),
                      label: const Text('Marcar'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.successColor,
                        side: const BorderSide(color: AppTheme.successColor),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _mostrarDialogoSustitucion,
                      icon: const Icon(Icons.swap_horiz, size: 16),
                      label: const Text('Sustituir'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.warningColor,
                        side: const BorderSide(color: AppTheme.warningColor),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Segunda fila: No disponible ocupando todo el ancho
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _mostrarDialogoNoDisponible,
                  icon: const Icon(Icons.close, size: 16),
                  label: const Text('No disponible'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.errorColor,
                    side: const BorderSide(color: AppTheme.errorColor),
                  ),
                ),
              ),
            ],
            // NUEVO: Botón de edición para productos ya preparados
            if (_estadoActual != 'pendiente') ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _mostrarDialogoReedicion(),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Reeditar estado'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryColor,
                    side: const BorderSide(color: AppTheme.primaryColor),
                  ),
                ),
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
