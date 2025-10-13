import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:tambo_admin/models/devoluion.dart';

import '../models/pedido.dart';
import '../providers/api_pedidos_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/resumen_preparacion_widget.dart';
import 'preparacion_pedido_screen.dart';

class PedidoDetailScreen extends StatelessWidget {
  final int pedidoId;

  const PedidoDetailScreen({
    super.key,
    required this.pedidoId,
  });

  @override
  Widget build(BuildContext context) {
    print('🔍 [DEBUG] Construyendo PedidoDetailScreen para pedido $pedidoId');
    return Consumer<ApiPedidosProvider>(
      builder: (context, provider, child) {
        return FutureBuilder<Pedido?>(
          future: provider.obtenerPedidoPorId(pedidoId),
          builder: (context, snapshot) {
            print(
                '🔍 [DEBUG] FutureBuilder state: ${snapshot.connectionState}');
            print('🔍 [DEBUG] Has error: ${snapshot.hasError}');
            print('🔍 [DEBUG] Has data: ${snapshot.hasData}');
            if (snapshot.hasError) {
              print('🔍 [DEBUG] Error: ${snapshot.error}');
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Scaffold(
                appBar: AppBar(
                  title: Text('Pedido $pedidoId'),
                ),
                body: const Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (snapshot.hasError) {
              return Scaffold(
                appBar: AppBar(
                  title: const Text('Error'),
                ),
                body: Center(
                  child: Text('Error al cargar el pedido: ${snapshot.error}'),
                ),
              );
            }

            final pedido = snapshot.data;
            if (pedido == null) {
              return Scaffold(
                appBar: AppBar(
                  title: const Text('Pedido no encontrado'),
                ),
                body: const Center(
                  child: Text('El pedido solicitado no existe'),
                ),
              );
            }

            return Scaffold(
              appBar: AppBar(
                title: Text('Pedido ${pedido.id}'),
                actions: [
                  IconButton(
                    tooltip: 'Añadir producto',
                    icon: const Icon(Icons.add_shopping_cart),
                    onPressed: () =>
                        _mostrarDialogoAgregarProducto(context, pedido.id),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'cambiar_estado':
                          _mostrarDialogoCambiarEstado(
                              context, pedido, provider);
                          break;
                        case 'contactar_cliente':
                          _contactarCliente(context, pedido);
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'cambiar_estado',
                        child: Row(
                          children: [
                            Icon(Icons.edit),
                            SizedBox(width: 8),
                            Text('Cambiar estado'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'contactar_cliente',
                        child: Row(
                          children: [
                            Icon(Icons.phone),
                            SizedBox(width: 8),
                            Text('Contactar cliente'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Estado y tipo de entrega
                    _buildEstadoCard(context, pedido),
                    const SizedBox(height: 16),

                    // Información del cliente
                    _buildClienteCard(context, pedido),
                    const SizedBox(height: 16),

                    // Información de entrega
                    _buildEntregaCard(context, pedido),
                    const SizedBox(height: 16),

                    // Card de bultos - Mostrar siempre (QUITAR CUALQUIER CONDICIÓN IF)
                    _buildBultosCard(context, pedido),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _procesarReembolso(context, pedido),
                        icon: const Icon(Icons.money),
                        label: const Text('Procesar reembolso'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),

                    // Resumen de preparación (añadir esta sección)
                    if (pedido.estado ==
                        '2') // Solo mostrar para pedidos en estado "preparado"
                      Column(
                        children: [
                          ResumenPreparacionWidget(
                            pedidoId: pedido.id,
                            montoTotal: pedido.resumen.total,
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),

                    // Productos
                    _buildProductosCard(context, pedido),
                    const SizedBox(height: 16),

                    // Resumen de pago
                    _buildResumenCard(context, pedido),
                    const SizedBox(height: 16),

                    // Observaciones
                    if (pedido.observacionesGenerales != null)
                      _buildObservacionesCard(context, pedido),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEstadoCard(BuildContext context, Pedido pedido) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: AppTheme.getEstadoColor(pedido.estado),
                ),
                const SizedBox(width: 8),
                Text(
                  'Estado del Pedido',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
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
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.getTipoEntregaColor(pedido.tipoEntrega),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    pedido.tipoEntregaTexto,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Fecha del pedido',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        pedido.fechaPedido != null
                            ? DateFormat('dd/MM/yyyy HH:mm')
                                .format(pedido.fechaPedido!)
                            : 'Fecha no disponible',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Entrega estimada',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        pedido.fechaEntregaEstimada != null
                            ? DateFormat('dd/MM/yyyy HH:mm')
                                .format(pedido.fechaEntregaEstimada!)
                            : 'Fecha no disponible',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (pedido.estado == '7') ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PreparacionPedidoScreen(
                          pedidoId: pedido.id,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.assignment),
                  label: const Text('Preparar pedido'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildClienteCard(BuildContext context, Pedido pedido) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.person_outline),
                const SizedBox(width: 8),
                Text(
                  'Información del Cliente',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.person),
              title: Text(pedido.cliente),
              subtitle: const Text('Cliente'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.email),
              title: const Text('Contactar cliente'),
              onTap: () => _contactarCliente(context, pedido),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.phone),
              title: const Text('Llamar cliente'),
              onTap: () => _contactarCliente(context, pedido),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEntregaCard(BuildContext context, Pedido pedido) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.local_shipping_outlined),
                const SizedBox(width: 8),
                Text(
                  'Información de Entrega',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.local_shipping),
              title: Text(pedido.tipoEntregaTexto),
              subtitle: const Text('Tipo de entrega'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule),
              title:
                  Text('Franja horaria: ${pedido.franja ?? 'No especificada'}'),
            ),
            if (pedido.repartidor != null) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.delivery_dining),
                title: Text('Repartidor: ${pedido.repartidor}'),
                subtitle: pedido.vehiculo != null
                    ? Text('Vehículo: ${pedido.vehiculo}')
                    : null,
              ),
            ],
            if (pedido.codigoRecogida != null) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.qr_code),
                title: Text('Código de recogida: ${pedido.codigoRecogida}'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProductosCard(BuildContext context, Pedido pedido) {
    // Debug: Imprimir información de categorización
    print('🔍 [DEBUG] Productos en pedido: ${pedido.productos.length}');
    print(
        '🔍 [DEBUG] Tiene productos agrupados: ${pedido.tieneProductosAgrupados}');

    // Imprimir categorías de productos individuales
    for (var i = 0; i < pedido.productos.length && i < 5; i++) {
      final producto = pedido.productos[i];
      print(
          '🔍 [DEBUG] Producto $i: ${producto.detalles} - Categoría: "${producto.categoria}"');
    }

    if (pedido.tieneProductosAgrupados) {
      print(
          '🔍 [DEBUG] Categorías agrupadas disponibles: ${pedido.productosAgrupados!.keys.toList()}');
      for (var categoria in pedido.productosAgrupados!.keys) {
        print(
            '🔍 [DEBUG] Categoría "$categoria": ${pedido.productosAgrupados![categoria]!.length} productos');
      }
    }

    // Usar productos agrupados si están disponibles
    Map<String, List<Producto>> productosPorCategoria;

    if (pedido.tieneProductosAgrupados) {
      // Usar la estructura agrupada del JSON
      productosPorCategoria = pedido.productosAgrupados!;
      print('🔍 [DEBUG] Usando estructura agrupada');
    } else {
      // Fallback: agrupar manualmente por categoría
      productosPorCategoria = {};
      for (final producto in pedido.productos) {
        final categoria = producto.categoria ?? 'OTROS';
        if (!productosPorCategoria.containsKey(categoria)) {
          productosPorCategoria[categoria] = [];
        }
        productosPorCategoria[categoria]!.add(producto);
      }
      print('🔍 [DEBUG] Usando agrupación manual');
      print(
          '🔍 [DEBUG] Categorías manuales: ${productosPorCategoria.keys.toList()}');
    }

    print(
        '🔍 [DEBUG] Categorías finales a mostrar: ${productosPorCategoria.keys.toList()}');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.shopping_cart_outlined),
                const SizedBox(width: 8),
                Text(
                  'Productos por Categorías (${pedido.productos.length})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.6, // Cambiado de 2.5 a 1.6 para más altura
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: productosPorCategoria.length,
              itemBuilder: (context, index) {
                final categoria = productosPorCategoria.keys.elementAt(index);
                final productos = productosPorCategoria[categoria]!;
                final total = productos.length;
                final subtotal = productos.fold<double>(
                  0.0,
                  (sum, producto) => sum + producto.subtotal,
                );

                return _buildCategoriaCard(
                  context,
                  pedido,
                  categoria,
                  total,
                  subtotal,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoriaCard(
    BuildContext context,
    Pedido pedido,
    String categoria,
    int totalProductos,
    double subtotal,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: _getCategoriaColor(categoria).withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getCategoriaColor(categoria).withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            // Navegar a la pantalla de preparación con la categoría preseleccionada
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PreparacionPedidoScreen(
                  pedidoId: pedido.id,
                  categoriaInicial: categoria,
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(8), // Reducido de 12 a 8
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    // Icono de la categoría
                    Container(
                      padding: const EdgeInsets.all(6), // Reducido de 8 a 6
                      decoration: BoxDecoration(
                        color: _getCategoriaColor(categoria).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        _getCategoriaIcon(categoria),
                        color: _getCategoriaColor(categoria),
                        size: 18, // Reducido de 20 a 18
                      ),
                    ),
                    const SizedBox(width: 6), // Reducido de 8 a 6
                    // Información de la categoría
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            categoria,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$totalProductos productos',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: _getCategoriaColor(categoria),
                                      fontWeight: FontWeight.w500,
                                      fontSize: 11,
                                    ),
                          ),
                          Text(
                            '${subtotal.toStringAsFixed(2)} €',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.grey[600],
                                      fontSize: 10,
                                    ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getCategoriaIcon(String categoria) {
    switch (categoria.toUpperCase()) {
      case 'CARNICERÍA':
        return Icons.restaurant_outlined;
      case 'CARNICERIA':
        return Icons.restaurant_outlined;
      case 'CHARCUTERÍA AL CORTE':
        return Icons.lunch_dining_outlined;
      case 'CHARCUTERIA AL CORTE':
        return Icons.lunch_dining_outlined;
      case 'CHARCUTERÍA':
        return Icons.lunch_dining_outlined;
      case 'CHARCUTERIA':
        return Icons.lunch_dining_outlined;
      case 'FRUTERÍA':
        return Icons.apple_outlined;
      case 'FRUTERIA':
        return Icons.apple_outlined;
      case 'OTROS':
        return Icons.shopping_basket_outlined;
      default:
        return Icons.shopping_basket_outlined;
    }
  }

  Color _getCategoriaColor(String categoria) {
    switch (categoria.toUpperCase()) {
      case 'CARNICERÍA':
      case 'CARNICERIA':
        return Colors.red;
      case 'CHARCUTERÍA AL CORTE':
      case 'CHARCUTERIA AL CORTE':
      case 'CHARCUTERÍA':
      case 'CHARCUTERIA':
        return Colors.orange;
      case 'FRUTERÍA':
      case 'FRUTERIA':
        return Colors.green;
      case 'OTROS':
      default:
        return Colors.grey;
    }
  }

  Widget _buildProductoItem(BuildContext context, Producto producto) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.inventory_2_outlined),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  producto.nombre ?? producto.detalles,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  '${producto.marca} - ${producto.categoria}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (producto.observaciones != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    producto.observaciones!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.orange[700],
                          fontStyle: FontStyle.italic,
                        ),
                  ),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                producto.cantidadTexto,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(
                '${producto.subtotal.toStringAsFixed(2)} €',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResumenCard(BuildContext context, Pedido pedido) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.receipt_outlined),
                const SizedBox(width: 8),
                Text(
                  'Resumen de Pago',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildResumenRow(
                'Subtotal productos', pedido.resumen.subtotalProductos ?? 0.0),
            _buildResumenRow('IVA', pedido.resumen.iva ?? 0.0),
            if (pedido.resumen.gastoEnvioTotal > 0)
              _buildResumenRow(
                  'Gastos de envío', pedido.resumen.gastoEnvioTotal),
            if (pedido.resumen.descuentoFidelizacion != null &&
                pedido.resumen.descuentoFidelizacion! > 0)
              _buildResumenRow('Descuento fidelización',
                  -pedido.resumen.descuentoFidelizacion!),
            const Divider(),
            _buildResumenRow('Total', pedido.resumen.total, isTotal: true),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  pedido.estadoPago == 'pagado'
                      ? Icons.check_circle
                      : Icons.pending,
                  color: pedido.estadoPago == 'pagado'
                      ? Colors.green
                      : Colors.orange,
                ),
                const SizedBox(width: 8),
                Text(
                  'Método de pago: ${_getMetodoPagoTexto(pedido.metodoPago)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            Text(
              'Estado: ${pedido.estadoPago == 'pagado' ? 'Pagado' : 'Pendiente de pago'}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: pedido.estadoPago == 'pagado'
                        ? Colors.green
                        : Colors.orange,
                  ),
            ),

            // Botón de reembolso - Solo aparece si el pedido está pagado
            if (pedido.estadoPago == 'pagado') ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _procesarReembolso(context, pedido),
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
          ],
        ),
      ),
    );
  }

  Widget _buildResumenRow(String concepto, double importe,
      {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            concepto,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
          Text(
            '${importe.toStringAsFixed(2)} €',
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildObservacionesCard(BuildContext context, Pedido pedido) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.note_outlined),
                const SizedBox(width: 8),
                Text(
                  'Observaciones',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              pedido.observacionesGenerales!,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  String _getMetodoPagoTexto(String metodoPago) {
    switch (metodoPago.toLowerCase()) {
      case 'tarjeta_credito':
        return 'Tarjeta de crédito';
      case 'efectivo':
        return 'Efectivo';
      case 'bizum':
        return 'Bizum';
      case 'transferencia':
        return 'Transferencia';
      default:
        return metodoPago;
    }
  }

  void _mostrarDialogoCambiarEstado(
      BuildContext context, Pedido pedido, ApiPedidosProvider provider) {
    final estados = [
      'preparando',
      'listo_recogida',
      'en_reparto',
      'entregado',
      'cancelado',
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cambiar Estado'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: estados.map((estado) {
            return ListTile(
              title: Text(_getEstadoTexto(estado)),
              leading: Radio<String>(
                value: estado,
                groupValue: pedido.estado,
                onChanged: (value) {
                  if (value != null) {
                    provider.actualizarEstadoPedido(pedido.id, value);
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            'Estado actualizado a ${_getEstadoTexto(value)}'),
                      ),
                    );
                  }
                },
              ),
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  String _getEstadoTexto(String estado) {
    switch (estado.toLowerCase()) {
      case 'preparando':
        return 'Preparando';
      case 'listo_recogida':
        return 'Listo para recogida';
      case 'en_reparto':
        return 'En reparto';
      case 'entregado':
        return 'Entregado';
      case 'cancelado':
        return 'Cancelado';
      default:
        return estado;
    }
  }

  void _contactarCliente(BuildContext context, Pedido pedido) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Contactar con ${pedido.cliente}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.phone),
              title: const Text('Llamar al cliente'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implementar llamada telefónica
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Función de llamada próximamente')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.email),
              title: const Text('Enviar email al cliente'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implementar envío de email
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Función de email próximamente')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.message),
              title: const Text('Enviar WhatsApp'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implementar WhatsApp
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Función de WhatsApp próximamente')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildBultosCard(BuildContext context, Pedido pedido) {
  print('_buildBultosCard llamado para pedido ${pedido.id}');
  print('observacionesBultos: "${pedido.observacionesBultos}"');
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.inventory_2_outlined, color: Colors.blue),
              const SizedBox(width: 8),
              Text(
                'Información de Bultos',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.blue[700],
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Text(
              pedido.observacionesBultos?.isNotEmpty == true
                  ? pedido.observacionesBultos!
                      .replaceAll(RegExp(r'<br ?/?>'), '  ')
                  : 'Sin información de bultos registrada',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: pedido.observacionesBultos?.isNotEmpty == true
                        ? Colors.blue[800]
                        : Colors.grey[600],
                    fontStyle: pedido.observacionesBultos?.isNotEmpty == true
                        ? FontStyle.normal
                        : FontStyle.italic,
                  ),
            ),
          ),
        ],
      ),
    ),
  );
}

void _procesarReembolso(BuildContext context, Pedido pedido) {
  // Obtener el provider
  final apiPedidosProvider =
      Provider.of<ApiPedidosProvider>(context, listen: false);

  // Mostrar diálogo de confirmación
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Procesar reembolso'),
      content: const Text(
          '¿Está seguro que desea procesar un reembolso para este pedido?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () async {
            Navigator.pop(context); // Cerrar diálogo

            // Mostrar indicador de carga
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => const Center(
                child: CircularProgressIndicator(),
              ),
            );

            try {
              // Obtener devoluciones del pedido
              final devoluciones =
                  await apiPedidosProvider.getDevolucionesPorPedido(pedido.id);

              // Cerrar diálogo de carga
              Navigator.pop(context);

              if (devoluciones.isNotEmpty) {
                // Mostrar detalles de devoluciones existentes
                _mostrarDetallesDevoluciones(context, devoluciones);
              } else {
                // Iniciar nueva devolución
                _iniciarNuevaDevolucion(context, pedido);
              }
            } catch (e) {
              // Cerrar diálogo de carga
              Navigator.pop(context);

              // Mostrar error
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error al procesar reembolso: $e'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          child: const Text('Confirmar'),
        ),
      ],
    ),
  );
}

void _mostrarDetallesDevoluciones(
    BuildContext context, List<Devolucion> devoluciones) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Devoluciones existentes'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: devoluciones.length,
          itemBuilder: (context, index) {
            final devolucion = devoluciones[index];
            return ListTile(
              title: Text('Devolución #${devolucion.id}'),
              subtitle: Text(
                'Importe: €${devolucion.importeDevolucion.toStringAsFixed(2)}\n'
                'Estado: ${devolucion.estado}\n'
                'Fecha: ${devolucion.fechaSolicitud.toString().substring(0, 16)}',
              ),
              trailing: Icon(
                devolucion.estado == 'completada'
                    ? Icons.check_circle
                    : Icons.pending,
                color: devolucion.estado == 'completada'
                    ? Colors.green
                    : Colors.orange,
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cerrar'),
        ),
      ],
    ),
  );
}

void _iniciarNuevaDevolucion(BuildContext context, Pedido pedido) {
  // Navegar a una pantalla de devolución o mostrar un diálogo para seleccionar productos
  // Por ahora, simplemente mostraremos un mensaje
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Funcionalidad de nueva devolución en desarrollo'),
      backgroundColor: Colors.blue,
    ),
  );
}

Future<void> _mostrarDialogoAgregarProducto(
    BuildContext context, int pedidoId) async {
  final idController = TextEditingController();
  final cantidadController = TextEditingController(text: '1');

  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        title: const Text('Añadir producto'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: idController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'ID de producto',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: cantidadController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Cantidad',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Añadir'),
          ),
        ],
      );
    },
  );

  if (result == true) {
    final idProducto = int.tryParse(idController.text.trim());
    final cantidad = double.tryParse(cantidadController.text.trim());
    if (idProducto == null || cantidad == null || cantidad <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Datos inválidos')),
      );
      return;
    }

    final provider = context.read<ApiPedidosProvider>();
    final pedidoActualizado = await provider.agregarProductoAPedido(
      pedidoId: pedidoId,
      idProducto: idProducto,
      cantidad: cantidad,
    );

    if (pedidoActualizado != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Producto añadido correctamente')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo añadir el producto')),
      );
    }
  }
}
