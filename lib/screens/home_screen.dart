import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/api_pedidos_provider.dart';
import '../models/pedido.dart';
import '../widgets/pedido_card.dart';
import '../widgets/filtros_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);

    // Cargar pedidos al iniciar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargarPedidos();
    });
  }

  void _cargarPedidos() {
    context.read<ApiPedidosProvider>().cargarPedidos();
  }

  void _refrescarPedidos() {
    context.read<ApiPedidosProvider>().cargarPedidos();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambo Admin'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refrescarPedidos,
          ),
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              // TODO: Implementar notificaciones
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          isScrollable: isWeb,
          tabs: const [
            Tab(text: 'Todos', icon: Icon(Icons.list_alt)),
            Tab(text: 'Preparando', icon: Icon(Icons.kitchen)),
            Tab(text: 'En Reparto', icon: Icon(Icons.local_shipping)),
            Tab(text: 'Urgentes', icon: Icon(Icons.priority_high)),
            Tab(text: 'Estadísticas', icon: Icon(Icons.analytics)),
          ],
        ),
      ),
      body: Consumer<ApiPedidosProvider>(
        builder: (context, provider, child) {
          return _buildContent(
            isLoading: provider.isLoading,
            error: provider.error,
            pedidos: provider.pedidos,
            pedidosPreparando: provider.obtenerPedidosPorEstado('preparando'),
            pedidosEnReparto: provider.obtenerPedidosPorEstado('en_reparto'),
            pedidosUrgentes: provider.pedidosUrgentes,
            onRefresh: () => provider.cargarPedidos(),
            onSearch: (value) => provider.buscarPedidos(value),
            provider: provider,
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Función de nuevo pedido próximamente'),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildContent({
    required bool isLoading,
    String? error,
    required List<Pedido> pedidos,
    required List<Pedido> pedidosPreparando,
    required List<Pedido> pedidosEnReparto,
    required List<Pedido> pedidosUrgentes,
    required VoidCallback onRefresh,
    required Function(String) onSearch,
    required ApiPedidosProvider provider,
  }) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (error != null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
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
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                error,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: onRefresh,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    final isWeb = MediaQuery.of(context).size.width > 600;

    // Layout responsive: diferente estructura para web y móvil
    if (isWeb) {
      return _buildWebLayout(
        pedidos: pedidos,
        pedidosPreparando: pedidosPreparando,
        pedidosEnReparto: pedidosEnReparto,
        pedidosUrgentes: pedidosUrgentes,
        onSearch: onSearch,
        provider: provider,
      );
    } else {
      return _buildMobileLayout(
        pedidos: pedidos,
        pedidosPreparando: pedidosPreparando,
        pedidosEnReparto: pedidosEnReparto,
        pedidosUrgentes: pedidosUrgentes,
        onSearch: onSearch,
        provider: provider,
      );
    }
  }

  Widget _buildWebLayout({
    required List<Pedido> pedidos,
    required List<Pedido> pedidosPreparando,
    required List<Pedido> pedidosEnReparto,
    required List<Pedido> pedidosUrgentes,
    required Function(String) onSearch,
    required ApiPedidosProvider provider,
  }) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 800),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Buscar por ID, cliente, email o teléfono...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              onSearch('');
                            },
                          )
                        : null,
                  ),
                  onChanged: onSearch,
                ),
                const SizedBox(height: 12),
                const FiltrosWidget(),
              ],
            ),
          ),
          Container(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height - 400,
            ),
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildPedidosList(pedidos),
                _buildPedidosList(pedidosPreparando),
                _buildPedidosList(pedidosEnReparto),
                _buildPedidosList(pedidosUrgentes),
                _buildEstadisticasTab(provider),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout({
    required List<Pedido> pedidos,
    required List<Pedido> pedidosPreparando,
    required List<Pedido> pedidosEnReparto,
    required List<Pedido> pedidosUrgentes,
    required Function(String) onSearch,
    required ApiPedidosProvider provider,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Buscar por ID, cliente, email o teléfono...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            onSearch('');
                          },
                        )
                      : null,
                ),
                onChanged: onSearch,
              ),
              const SizedBox(height: 12),
              const FiltrosWidget(),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildPedidosList(pedidos),
              _buildPedidosList(pedidosPreparando),
              _buildPedidosList(pedidosEnReparto),
              _buildPedidosList(pedidosUrgentes),
              _buildEstadisticasTab(provider),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPedidosList(List<Pedido> pedidos) {
    if (pedidos.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No hay pedidos para mostrar',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    final isWeb = MediaQuery.of(context).size.width > 600;

    if (isWeb) {
      return GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: pedidos.length,
        itemBuilder: (context, index) {
          return PedidoCard(
            pedido: pedidos[index],
            onTap: () => _verDetallePedido(pedidos[index].id),
            onEstadoChanged: (nuevoEstado) =>
                _actualizarEstado(pedidos[index].id, nuevoEstado),
          );
        },
      );
    } else {
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: pedidos.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: PedidoCard(
              pedido: pedidos[index],
              onTap: () => _verDetallePedido(pedidos[index].id),
              onEstadoChanged: (nuevoEstado) =>
                  _actualizarEstado(pedidos[index].id, nuevoEstado),
            ),
          );
        },
      );
    }
  }

  void _verDetallePedido(int pedidoId) {
    context.go('/preparacion/$pedidoId');
  }

  void _actualizarEstado(int pedidoId, String nuevoEstado) {
    context
        .read<ApiPedidosProvider>()
        .actualizarEstadoPedido(pedidoId, nuevoEstado);
  }

  Widget _buildEstadisticasTab(ApiPedidosProvider provider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Estadísticas Generales',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          _buildEstadisticasCards(provider),
          const SizedBox(height: 24),
          Text(
            'Resumen por Estado',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          _buildResumenEstados(provider),
        ],
      ),
    );
  }

  Widget _buildEstadisticasCards(ApiPedidosProvider provider) {
    int totalPedidos = provider.pedidos.length;
    double ventasTotal =
        provider.pedidos.fold(0.0, (sum, p) => sum + p.resumen.total);
    int pedidosHoy = provider.pedidos
        .where((p) =>
            p.fechaPedido != null &&
            p.fechaPedido!.day == DateTime.now().day &&
            p.fechaPedido!.month == DateTime.now().month &&
            p.fechaPedido!.year == DateTime.now().year)
        .length;

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
      childAspectRatio: 1.5,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        _buildEstadisticaCard(
          'Total Pedidos',
          totalPedidos.toString(),
          Icons.shopping_cart,
          Colors.blue,
        ),
        _buildEstadisticaCard(
          'Ventas Total',
          '€${ventasTotal.toStringAsFixed(2)}',
          Icons.euro,
          Colors.green,
        ),
        _buildEstadisticaCard(
          'Pedidos Hoy',
          pedidosHoy.toString(),
          Icons.today,
          Colors.orange,
        ),
      ],
    );
  }

  Widget _buildEstadisticaCard(
      String titulo, String valor, IconData icono, Color color) {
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icono, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            valor,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildResumenEstados(ApiPedidosProvider provider) {
    int preparando = provider.obtenerPedidosPorEstado('preparando').length;
    int enReparto = provider.obtenerPedidosPorEstado('en_reparto').length;
    int entregados = provider.obtenerPedidosPorEstado('entregado').length;

    return Column(
      children: [
        _buildEstadoRow('Preparando', preparando, Colors.orange),
        _buildEstadoRow('En Reparto', enReparto, Colors.blue),
        _buildEstadoRow('Entregados', entregados, Colors.green),
      ],
    );
  }

  Widget _buildEstadoRow(String estado, int cantidad, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            estado,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            cantidad.toString(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
