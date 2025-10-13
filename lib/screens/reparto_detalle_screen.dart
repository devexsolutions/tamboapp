import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/pedido.dart';
import '../providers/api_pedidos_provider.dart';
import '../theme/app_theme.dart';

class RepartoDetalleScreen extends StatefulWidget {
  final Pedido pedido;

  const RepartoDetalleScreen({
    Key? key,
    required this.pedido,
  }) : super(key: key);

  @override
  State<RepartoDetalleScreen> createState() => _RepartoDetalleScreenState();
}

class _RepartoDetalleScreenState extends State<RepartoDetalleScreen> {
  late Future<Pedido?> _pedidoFuture;

  @override
  void initState() {
    super.initState();
    // Cargar los datos completos del pedido usando getPedidoById
    _pedidoFuture = _cargarPedidoCompleto();
  }

  Future<Pedido?> _cargarPedidoCompleto() async {
    print('🔄 Cargando datos completos del pedido ${widget.pedido.id}...');
    final provider = Provider.of<ApiPedidosProvider>(context, listen: false);
    final pedidoCompleto = await provider.obtenerPedidoPorId(
      widget.pedido.id,
      actualizarLocal: false, // Evitar que modifique la lista de Reparto
    );

    if (pedidoCompleto != null) {
      print('✅ Pedido completo cargado exitosamente');
      print(
          '🔍 clienteObj después de cargar: ${pedidoCompleto.clienteObj != null}');
      if (pedidoCompleto.clienteObj != null) {
        print('👤 Cliente: ${pedidoCompleto.clienteObj!.nombre}');
        print('📧 Email: "${pedidoCompleto.clienteObj!.email}"');
        print('📞 Teléfono: "${pedidoCompleto.clienteObj!.telefono}"');
        print(
            '🏠 Dirección: ${pedidoCompleto.clienteObj!.direccionEntrega != null}');
      }
    } else {
      print('❌ Error al cargar pedido completo');
    }

    return pedidoCompleto;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Detalle Reparto #${widget.pedido.id}'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<Pedido?>(
        future: _pedidoFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Cargando detalles del pedido...'),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, color: Colors.red, size: 64),
                  const SizedBox(height: 16),
                  Text('Error al cargar el pedido: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _pedidoFuture = _cargarPedidoCompleto();
                      });
                    },
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          final pedidoCompleto = snapshot.data;
          if (pedidoCompleto == null) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.warning, color: Colors.orange, size: 64),
                  SizedBox(height: 16),
                  Text('No se pudo cargar el pedido'),
                ],
              ),
            );
          }

          // Usar el pedido completo en lugar del pedido básico
          return _buildContent(pedidoCompleto);
        },
      ),
    );
  }

  Widget _buildContent(Pedido pedido) {
    // 🔍 TRAZAS DETALLADAS DEL OBJETO PEDIDO COMPLETO
    print('🔍 === TRAZAS DETALLADAS DEL PEDIDO COMPLETO ${pedido.id} ===');
    print('📋 Estado: ${pedido.estado}');
    print('👤 Cliente (string): "${pedido.cliente}"');
    print('💰 Total: ${pedido.total}');
    print('🚚 Tipo entrega: ${pedido.tipoEntrega}');
    print('💳 Método pago: ${pedido.metodoPago}');
    print('📝 Observaciones: ${pedido.observaciones}');
    print('📝 Observaciones generales: ${pedido.observacionesGenerales}');
    print('⏰ Franja: ${pedido.franja}');
    print('⏰ Franja horaria: ${pedido.franjaHoraria}');

    // Verificar si existe clienteObj
    print('🔍 clienteObj existe: ${pedido.clienteObj != null}');

    if (pedido.clienteObj != null) {
      print('👤 clienteObj.id: ${pedido.clienteObj!.id}');
      print('👤 clienteObj.nombre: "${pedido.clienteObj!.nombre}"');
      print(
          '📧 clienteObj.email: "${pedido.clienteObj!.email}" (length: ${pedido.clienteObj!.email.length})');
      print(
          '📞 clienteObj.telefono: "${pedido.clienteObj!.telefono}" (length: ${pedido.clienteObj!.telefono.length})');
      print(
          '🏠 direccionEntrega existe: ${pedido.clienteObj!.direccionEntrega != null}');

      if (pedido.clienteObj!.direccionEntrega != null) {
        final direccion = pedido.clienteObj!.direccionEntrega!;
        print('🏠 direccion.calle: "${direccion.calle}"');
        print('🏠 direccion.ciudad: "${direccion.ciudad}"');
        print('🏠 direccion.codigoPostal: "${direccion.codigoPostal}"');
        print('🏠 direccion.provincia: "${direccion.provincia}"');
        print('🏠 direccion.pais: "${direccion.pais}"');
        print('🏠 direccion.instrucciones: "${direccion.instrucciones}"');
        print('🏠 direccionCompleta: "${direccion.direccionCompleta}"');
      } else {
        print('❌ direccionEntrega es NULL');
      }
    } else {
      print('❌ clienteObj es NULL - construyendo manualmente');
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Información general del pedido
          _buildInfoPedido(context, pedido),
          const SizedBox(height: 16),

          // Información del cliente
          _buildInfoCliente(context, pedido),
          const SizedBox(height: 16),

          // Contacto del cliente
          _buildContactoCliente(context, pedido),
          const SizedBox(height: 16),

          // Información de bultos
          _buildInfoBultos(context, pedido),
          const SizedBox(height: 16),

          // Productos del pedido
          _buildProductosPedido(context, pedido),
          const SizedBox(height: 16),

          // Resumen del pedido
          _buildResumenPedido(context, pedido),
          const SizedBox(height: 32),

          // Botón para marcar como entregado
          if (pedido.estado.toLowerCase() != 'entregado' &&
              pedido.estado != '9')
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _marcarEntregado(context, pedido),
                icon: const Icon(Icons.check_circle),
                label: const Text('Marcar como entregado'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoPedido(BuildContext context, Pedido pedido) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.receipt_long, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Pedido #${pedido.id}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.info,
              'Estado',
              pedido.estadoDesc ?? pedido.estado,
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.local_shipping,
              'Tipo de entrega',
              pedido.tipoEntrega,
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.schedule,
              'Franja horaria',
              ((pedido.franjaHoraria?.trim().isNotEmpty ?? false)
                  ? pedido.franjaHoraria!.trim()
                  : ((pedido.franja?.trim().isNotEmpty ?? false)
                      ? pedido.franja!.trim()
                      : 'No especificada')),
            ),
            const SizedBox(height: 8),
            if (pedido.fechaPedido != null)
              _buildInfoRow(
                Icons.calendar_today,
                'Fecha pedido',
                '${pedido.fechaPedido!.day}/${pedido.fechaPedido!.month}/${pedido.fechaPedido!.year}',
              ),
            const SizedBox(height: 8),
            if (pedido.fechaEntregaEstimada != null)
              _buildInfoRow(
                Icons.event,
                'Fecha entrega estimada',
                '${pedido.fechaEntregaEstimada!.day}/${pedido.fechaEntregaEstimada!.month}/${pedido.fechaEntregaEstimada!.year}',
              ),
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.payment,
              'Método de pago',
              pedido.metodoPago,
            ),
            if (pedido.observaciones?.isNotEmpty ?? false) ...[
              const SizedBox(height: 8),
              _buildInfoRow(
                Icons.note,
                'Observaciones',
                pedido.observaciones ?? '',
              ),
            ],
            if (pedido.observacionesGenerales?.isNotEmpty ?? false) ...[
              const SizedBox(height: 8),
              _buildInfoRow(
                Icons.comment,
                'Observaciones generales',
                pedido.observacionesGenerales ?? '',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCliente(BuildContext context, Pedido pedido) {
    print(
        '🔍 _buildInfoCliente - clienteObj: ${pedido.clienteObj != null ? "EXISTS" : "NULL"}');

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Información del Cliente',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),

            // Información básica del cliente
            _buildInfoRow(
              Icons.account_circle,
              'Nombre',
              pedido.clienteObj?.nombre ?? pedido.cliente,
            ),
            const SizedBox(height: 8),

            // Email
            if (pedido.clienteObj?.email != null &&
                pedido.clienteObj!.email.isNotEmpty)
              _buildInfoRow(
                Icons.email,
                'Email',
                pedido.clienteObj!.email,
              )
            else
              _buildInfoRow(
                Icons.email_outlined,
                'Email',
                'No disponible (${pedido.clienteObj?.email ?? "NULL"})',
              ),
            const SizedBox(height: 8),

            // Teléfono
            if (pedido.clienteObj?.telefono != null &&
                pedido.clienteObj!.telefono.isNotEmpty)
              _buildInfoRow(
                Icons.phone,
                'Teléfono',
                pedido.clienteObj!.telefono,
              )
            else
              _buildInfoRow(
                Icons.phone_disabled,
                'Teléfono',
                'No disponible (${pedido.clienteObj?.telefono ?? "NULL"})',
              ),
            const SizedBox(height: 8),

            // Dirección
            if (pedido.clienteObj?.direccionEntrega != null)
              _buildInfoRow(
                Icons.location_on,
                'Dirección',
                pedido.clienteObj!.direccionEntrega!.direccionCompleta,
              )
            else
              _buildInfoRow(
                Icons.location_off,
                'Dirección',
                'No disponible (direccionEntrega: ${pedido.clienteObj?.direccionEntrega != null ? "EXISTS but empty" : "NULL"})',
              ),

            // Instrucciones si existen
            if (pedido.clienteObj?.direccionEntrega?.instrucciones != null &&
                pedido.clienteObj!.direccionEntrega!.instrucciones!.isNotEmpty)
              Column(
                children: [
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    Icons.info_outline,
                    'Instrucciones',
                    pedido.clienteObj!.direccionEntrega!.instrucciones!,
                  ),
                ],
              ),

            // Información de depuración visual
            const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }

  Widget _buildContactoCliente(BuildContext context, Pedido pedido) {
    final telefono = pedido.clienteObj?.telefono ?? '';
    print('🔍 _buildContactoCliente - telefono: "$telefono"');

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.contact_phone, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Contacto Cliente',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 16),
            if (telefono.isNotEmpty) ...[
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _realizarLlamada(telefono),
                      icon: const Icon(Icons.phone),
                      label: Text('Llamar: $telefono'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _enviarWhatsApp(telefono, pedido.id),
                      icon: const Icon(Icons.message),
                      label: Text('WhatsApp: $telefono'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[700],
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  border: Border.all(color: Colors.orange),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning, color: Colors.orange),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'No hay información de contacto disponible para este cliente',
                        style: TextStyle(color: Colors.orange[800]),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBultos(BuildContext context, Pedido pedido) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.inventory_2, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Información de Bultos',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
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
                      Icon(Icons.inventory, color: Colors.blue[700]),
                      const SizedBox(width: 8),
                      Text(
                        'Detalles del envío',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    pedido.observacionesBultos?.isNotEmpty == true
                        ? pedido.observacionesBultos!
                            .replaceAll(RegExp(r'<br ?/?>'), '\n')
                            .trim()
                        : 'Sin información de bultos registrada',
                    style: TextStyle(
                      color: pedido.observacionesBultos?.isNotEmpty == true
                          ? Colors.blue[800]
                          : Colors.grey[600],
                      fontStyle: pedido.observacionesBultos?.isNotEmpty == true
                          ? FontStyle.normal
                          : FontStyle.italic,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductosPedido(BuildContext context, Pedido pedido) {
    return const SizedBox.shrink();
  }

  Widget _buildResumenPedido(BuildContext context, Pedido pedido) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.receipt, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Resumen del Pedido',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            _buildResumenRow(
                'Subtotal', '€${pedido.resumen.subtotal.toStringAsFixed(2)}'),
            _buildResumenRow(
                'Total productos', '${pedido.resumen.totalProductos}'),
            _buildResumenRow('Total items', '${pedido.resumen.totalItems}'),
            if (pedido.resumen.descuentos > 0)
              _buildResumenRow('Descuentos',
                  '-€${pedido.resumen.descuentos.toStringAsFixed(2)}'),
            if (pedido.resumen.impuestos > 0)
              _buildResumenRow('Impuestos',
                  '€${pedido.resumen.impuestos.toStringAsFixed(2)}'),
            if (pedido.resumen.gastosEnvio > 0)
              _buildResumenRow('Gastos de envío',
                  '€${pedido.resumen.gastosEnvio.toStringAsFixed(2)}'),
            const Divider(),
            _buildResumenRow(
              'TOTAL',
              '€${pedido.resumen.total.toStringAsFixed(2)}',
              isTotal: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResumenRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
              color: isTotal ? AppTheme.primaryColor : null,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
              color: isTotal ? AppTheme.primaryColor : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _realizarLlamada(String telefono) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: telefono,
    );

    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      } else {
        throw 'No se puede realizar la llamada a $telefono';
      }
    } catch (e) {
      debugPrint('Error al realizar llamada: $e');
    }
  }

  Future<void> _enviarWhatsApp(String telefono, int pedidoId) async {
    // Limpiar el número de teléfono (quitar espacios, guiones, etc.)
    final telefonoLimpio = telefono.replaceAll(RegExp(r'[^\d+]'), '');

    // Mensaje predeterminado para el pedido
    final mensaje =
        'Hola, soy el repartidor de Tambo. Te contacto sobre tu pedido $pedidoId.';

    final Uri launchUri = Uri(
      scheme: 'https',
      host: 'wa.me',
      path: '/$telefonoLimpio',
      queryParameters: {'text': mensaje},
    );

    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri, mode: LaunchMode.externalApplication);
      } else {
        throw 'No se puede abrir WhatsApp';
      }
    } catch (e) {
      debugPrint('Error al abrir WhatsApp: $e');
    }
  }

  Future<void> _marcarEntregado(BuildContext context, Pedido pedido) async {
    final provider = Provider.of<ApiPedidosProvider>(context, listen: false);

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar entrega'),
        content:
            Text('¿Confirmas que el pedido ${pedido.id} ha sido entregado?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancelar')),
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Confirmar')),
        ],
      ),
    );

    if (confirmado == true) {
      final ok = await provider.actualizarEstadoPedido(pedido.id, 'entregado');
      if (!mounted) return;

      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Pedido ${pedido.id} marcado como entregado')),
        );
        Navigator.of(context).pop(); // Volver a la lista de reparto
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al marcar como entregado')),
        );
      }
    }
  }
}
