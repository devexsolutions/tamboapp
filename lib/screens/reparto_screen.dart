import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/api_pedidos_provider.dart';
import '../models/pedido.dart';
import '../theme/app_theme.dart';
import '../widgets/pedido_card.dart';

class RepartoScreen extends StatefulWidget {
  const RepartoScreen({super.key});

  @override
  State<RepartoScreen> createState() => _RepartoScreenState();
}

class _RepartoScreenState extends State<RepartoScreen> {
  String _filtroSeleccionado = 'todos';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Reparto'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                _filtroSeleccionado = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'todos',
                child: Text('Todos los pedidos'),
              ),
              const PopupMenuItem(
                value: 'listo_recogida',
                child: Text('Listos para recogida'),
              ),
              const PopupMenuItem(
                value: 'en_reparto',
                child: Text('En reparto'),
              ),
              const PopupMenuItem(
                value: 'entregado',
                child: Text('Entregados'),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<ApiPedidosProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error al cargar los pedidos',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    provider.error!,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.cargarPedidos(refresh: true),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          final pedidosReparto = _obtenerPedidosReparto(provider.pedidos);

          if (pedidosReparto.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.local_shipping_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No hay pedidos para reparto',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Los pedidos aparecerán aquí cuando estén listos para entrega',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Estadísticas de reparto
              _buildEstadisticasReparto(pedidosReparto),
              // Lista de pedidos
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => provider.cargarPedidos(refresh: true),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: pedidosReparto.length,
                    itemBuilder: (context, index) {
                      final pedido = pedidosReparto[index];
                      return PedidoCard(
                        pedido: pedido,
                        onTap: () => _mostrarDetalleReparto(context, pedido),
                        onEstadoChanged: (nuevoEstado) {
                          provider.actualizarEstadoPedido(
                              pedido.id, nuevoEstado);
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Pedido> _obtenerPedidosReparto(List<Pedido> pedidos) {
    final pedidosBase = pedidos.where((pedido) {
      return pedido.estado == 'listo_recogida' ||
          pedido.estado == 'en_reparto' ||
          pedido.estado == 'entregado';
    }).toList();

    if (_filtroSeleccionado == 'todos') {
      return pedidosBase;
    }

    return pedidosBase
        .where((pedido) => pedido.estado == _filtroSeleccionado)
        .toList();
  }

  Widget _buildEstadisticasReparto(List<Pedido> pedidos) {
    final listosRecogida =
        pedidos.where((p) => p.estado == 'listo_recogida').length;
    final enReparto = pedidos.where((p) => p.estado == 'en_reparto').length;
    final entregados = pedidos.where((p) => p.estado == 'entregado').length;

    return Container(
      margin: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _buildEstadisticaCard(
              'Listos',
              listosRecogida.toString(),
              AppTheme.warningColor,
              Icons.inventory,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildEstadisticaCard(
              'En reparto',
              enReparto.toString(),
              AppTheme.primaryColor,
              Icons.local_shipping,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildEstadisticaCard(
              'Entregados',
              entregados.toString(),
              AppTheme.successColor,
              Icons.check_circle,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEstadisticaCard(
      String titulo, String valor, Color color, IconData icono) {
    return Container(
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
        children: [
          Icon(icono, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            valor,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  void _mostrarDetalleReparto(BuildContext context, Pedido pedido) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) {
          return Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle del modal
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Título
                Text(
                  'Pedido ${pedido.id}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                // Contenido scrolleable
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoCliente(context, pedido),
                        const SizedBox(height: 16),
                        _buildInfoEntrega(context, pedido),
                        const SizedBox(height: 16),
                        _buildAccionesReparto(context, pedido),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoCliente(BuildContext context, Pedido pedido) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cliente',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.person),
              title: Text(pedido.clienteObj?.nombre ?? pedido.cliente),
              subtitle: pedido.clienteObj?.telefono != null
                  ? Text(pedido.clienteObj!.telefono)
                  : null,
            ),
            if (pedido.clienteObj?.direccionEntrega != null)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.location_on),
                title: Text(
                    pedido.clienteObj!.direccionEntrega!.direccionCompleta),
                subtitle: pedido.clienteObj!.direccionEntrega!.instrucciones !=
                        null
                    ? Text(pedido.clienteObj!.direccionEntrega!.instrucciones!)
                    : null,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoEntrega(BuildContext context, Pedido pedido) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información de entrega',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.schedule),
              title: Text('Entrega estimada'),
              // subtitle: Text(
              // DateFormat('dd/MM/yyyy HH:mm')
              //     .format(pedido.fechaEntregaEstimada),
              // ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.local_shipping),
              title: Text(pedido.tipoEntregaTexto),
              subtitle: Text('Franja: ${pedido.franja ?? 'No especificada'}'),
            ),
            if (pedido.repartidor != null)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.person_outline),
                title: Text('Repartidor: ${pedido.repartidor}'),
                subtitle: pedido.vehiculo != null
                    ? Text('Vehículo: ${pedido.vehiculo}')
                    : null,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccionesReparto(BuildContext context, Pedido pedido) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Acciones',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            if (pedido.estado == 'listo_recogida') ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _iniciarReparto(context, pedido),
                  icon: const Icon(Icons.local_shipping),
                  label: const Text('Iniciar reparto'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                  ),
                ),
              ),
            ],
            if (pedido.estado == 'en_reparto') ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _marcarEntregado(context, pedido),
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Marcar como entregado'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.successColor,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _reportarProblema(context, pedido),
                  icon: const Icon(Icons.report_problem),
                  label: const Text('Reportar problema'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.errorColor,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _contactarCliente(context, pedido),
                icon: const Icon(Icons.phone),
                label: const Text('Contactar cliente'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _iniciarReparto(BuildContext context, Pedido pedido) {
    final provider = Provider.of<ApiPedidosProvider>(context, listen: false);
    provider.actualizarEstadoPedido(pedido.id, 'en_reparto');
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Reparto iniciado para pedido ${pedido.id}'),
        backgroundColor: AppTheme.primaryColor,
      ),
    );
  }

  void _marcarEntregado(BuildContext context, Pedido pedido) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar entrega'),
        content:
            Text('¿Confirmas que el pedido ${pedido.id} ha sido entregado?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final provider =
                  Provider.of<ApiPedidosProvider>(context, listen: false);
              provider.actualizarEstadoPedido(pedido.id, 'entregado');
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Pedido ${pedido.id} marcado como entregado'),
                  backgroundColor: AppTheme.successColor,
                ),
              );
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  void _reportarProblema(BuildContext context, Pedido pedido) {
    final problemaController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reportar problema'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Describe el problema con el pedido ${pedido.id}:'),
            const SizedBox(height: 16),
            TextField(
              controller: problemaController,
              decoration: const InputDecoration(
                hintText: 'Describe el problema...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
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
              if (problemaController.text.isNotEmpty) {
                Navigator.pop(context);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content:
                        Text('Problema reportado para pedido ${pedido.id}'),
                    backgroundColor: AppTheme.warningColor,
                  ),
                );
              }
            },
            child: const Text('Reportar'),
          ),
        ],
      ),
    );
  }

  void _contactarCliente(BuildContext context, Pedido pedido) {
    final nombreCliente = pedido.clienteObj?.nombre ?? pedido.cliente;
    final telefonoCliente = pedido.clienteObj?.telefono ?? 'No disponible';

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Contactar con $nombreCliente',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.phone),
              title: Text('Llamar a $telefonoCliente'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Función de llamada próximamente')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.message),
              title: const Text('Enviar WhatsApp'),
              onTap: () {
                Navigator.pop(context);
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
