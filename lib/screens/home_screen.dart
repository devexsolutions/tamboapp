import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'dart:async'; // Añadir importación para Timer
import '../providers/api_pedidos_provider.dart';
import '../models/pedido.dart';
import '../widgets/pedido_card.dart';
import '../widgets/filtros_widget.dart';
import '../widgets/loading_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchTimer; // Mover a la clase principal

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this); // Cambiar de 2 a 3

    // Cargar pedidos al iniciar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargarPedidos();
    });
  }

  void _cargarPedidos() {
    final provider = context.read<ApiPedidosProvider>();
    // CORREGIDO: No llamar setLoading manualmente, el provider lo maneja
    provider.cargarPedidos(refresh: true);
  }

  void _refrescarPedidos() {
    context
        .read<ApiPedidosProvider>()
        .cargarPedidos(refresh: true); // CORREGIDO: Añadir refresh: true
  }

  // Mover método de la clase anidada a la principal
  void _onSearchChanged(String query) {
    // Cancelar timer anterior
    _searchTimer?.cancel();

    // Filtrado local instantáneo para UX fluida
    final provider = Provider.of<ApiPedidosProvider>(context, listen: false);

    if (query.length < 3) {
      // Solo filtrado local para consultas cortas
      // provider.filtrarLocalmente(query);
    } else {
      // Debounce para búsquedas en servidor
      _searchTimer = Timer(const Duration(milliseconds: 300), () {
        provider.buscarPedidos(query);
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _searchTimer?.cancel(); // Cancelar timer al destruir el widget
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambo Gestión Pedidos'),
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
            Tab(text: 'Pendientes', icon: Icon(Icons.pending_actions)),
            Tab(text: 'Preparando', icon: Icon(Icons.kitchen)),
            Tab(text: 'Preparados', icon: Icon(Icons.check_circle)),
          ],
        ),
      ),
      body: Consumer<ApiPedidosProvider>(
        builder: (context, provider, child) {
          // Filtrar pedidos por estado correctamente
          final pedidosPendientes = _obtenerPedidosPendientes(provider);
          final pedidosPreparando =
              provider.pedidos.where((p) => p.estado == '7').toList();
          final pedidosPreparados = _obtenerPedidosPreparados(provider);

          // Debug logs
          print(
              '🎯 [DEBUG] Estados disponibles: ${provider.pedidos.map((p) => p.estado).toSet().toList()}');
          print(
              '📊 [DEBUG] Pendientes: ${pedidosPendientes.length}, Preparando: ${pedidosPreparando.length}, Preparados: ${pedidosPreparados.length}');

          return _buildContent(
            isLoading: provider.isLoading,
            error: provider.error,
            pedidosPendientes: pedidosPendientes,
            pedidosPreparando: pedidosPreparando,
            pedidosPreparados: pedidosPreparados,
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

  // Método para obtener pedidos pendientes (estados iniciales)
  List<Pedido> _obtenerPedidosPendientes(ApiPedidosProvider provider) {
    print('🔍 [DEBUG] Obteniendo pedidos pendientes...');
    print(
        '📊 [DEBUG] Total de pedidos disponibles: ${provider.pedidos.length}');

    // NUEVO: Mostrar todos los estados disponibles para debugging
    final estadosUnicos =
        provider.pedidos.map((p) => p.estado).toSet().toList();
    print('📋 [DEBUG] Estados únicos encontrados: $estadosUnicos');

    final pedidosPendientes = provider.pedidos.where((pedido) {
      // CORREGIDO: Verificar múltiples posibles estados pendientes
      final esPendiente = pedido.estado == '1' || pedido.estado == 'pendiente';

      if (esPendiente) {
        print(
            '✅ [DEBUG] Pedido pendiente encontrado: ID=${pedido.id}, Estado=${pedido.estado}, Cliente=${pedido.cliente}');
      }

      return esPendiente;
    }).toList();

    print(
        '📋 [DEBUG] Total pedidos pendientes encontrados: ${pedidosPendientes.length}');

    return pedidosPendientes;
  }

  // Método para obtener pedidos preparados (listos)
  List<Pedido> _obtenerPedidosPreparados(ApiPedidosProvider provider) {
    print('🔍 [DEBUG] Obteniendo pedidos preparados...');
    print(
        '📊 [DEBUG] Total de pedidos disponibles: ${provider.pedidos.length}');

    // MEJORADO: Mostrar todos los estados disponibles para debugging
    final estadosUnicos =
        provider.pedidos.map((p) => p.estado).toSet().toList();
    print('📋 [DEBUG] Estados únicos en la base de datos: $estadosUnicos');

    final pedidosPreparados = provider.pedidos.where((pedido) {
      // CORREGIDO: Solo mostrar pedidos con estado = '2' (Servido/Preparado)
      final esPreparado = pedido.estado == '2';

      if (esPreparado) {
        print(
            '✅ [DEBUG] Pedido preparado encontrado: ID=${pedido.id}, Estado="${pedido.estado}", Cliente=${pedido.cliente}, ObservacionesBultos="${pedido.observacionesBultos}"');
      }

      return esPreparado;
    }).toList();

    print(
        '📋 [DEBUG] Total pedidos preparados encontrados: ${pedidosPreparados.length}');
    print(
        '📋 [DEBUG] Estados encontrados: ${pedidosPreparados.map((p) => p.estado).toSet().toList()}');

    return pedidosPreparados;
  }

  // Método para obtener pedidos preparando (en proceso)
  List<Pedido> _obtenerPedidosPreparando(ApiPedidosProvider provider) {
    print('🔍 [DEBUG] Obteniendo pedidos preparando...');
    print(
        '📊 [DEBUG] Total de pedidos disponibles: ${provider.pedidos.length}');

    final pedidosPreparando = provider.pedidos.where((pedido) {
      // Si quieres separar "preparando" de "preparados", podrías usar otro estado
      // Por ahora, devuelvo lista vacía ya que pareces usar solo "Pendientes" y "Preparados"
      return false;
    }).toList();

    print(
        '📋 [DEBUG] Total pedidos preparando encontrados: ${pedidosPreparando.length}');

    return pedidosPreparando;
  }

  Widget _buildContent({
    required bool isLoading,
    String? error,
    required List<Pedido> pedidosPendientes,
    required List<Pedido> pedidosPreparando,
    required List<Pedido> pedidosPreparados,
    required VoidCallback onRefresh,
    required Function(String) onSearch,
    required ApiPedidosProvider provider,
  }) {
    print(
        '🔄 [DEBUG] isLoading: $isLoading, pedidos count: ${provider.pedidos.length}'); // Log mejorado

    if (isLoading) {
      print('🎯 [DEBUG] Mostrando LoadingWidget'); // Log adicional
      return const LoadingWidget(
        message: 'Cargando pedidos...',
        size: 120.0,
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
        pedidosPendientes: pedidosPendientes,
        pedidosPreparando: pedidosPreparando,
        pedidosPreparados: pedidosPreparados,
        onSearch: onSearch,
        provider: provider,
      );
    } else {
      return _buildMobileLayout(
        pedidosPendientes: pedidosPendientes,
        pedidosPreparando: pedidosPreparando,
        pedidosPreparados: pedidosPreparados,
        onSearch: onSearch,
        provider: provider,
      );
    }
  }

  Widget _buildWebLayout({
    required List<Pedido> pedidosPendientes,
    required List<Pedido> pedidosPreparando,
    required List<Pedido> pedidosPreparados,
    required Function(String) onSearch,
    required ApiPedidosProvider provider,
  }) {
    return Column(
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 800),
          padding: const EdgeInsets.all(16),
          child: const Column(
            children: [
              // COMENTADO: Caja de búsqueda oculta
              /*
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
              */
              FiltrosWidget(),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildPedidosList(pedidosPendientes),
              _buildPedidosList(pedidosPreparando),
              _buildPedidosList(pedidosPreparados),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout({
    required List<Pedido> pedidosPendientes,
    required List<Pedido> pedidosPreparando,
    required List<Pedido> pedidosPreparados,
    required Function(String) onSearch,
    required ApiPedidosProvider provider,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // COMENTADO: Caja de búsqueda oculta
              /*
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
              */
              const FiltrosWidget(),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildPedidosList(pedidosPendientes),
              _buildPedidosList(pedidosPreparando),
              _buildPedidosList(pedidosPreparados),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPedidosList(List<Pedido> pedidos) {
    print(
        '📱 [DEBUG] Construyendo lista de pedidos con ${pedidos.length} elementos');

    if (pedidos.isNotEmpty) {
      print('📱 [DEBUG] Primeros pedidos en la lista:');
      for (int i = 0; i < pedidos.length && i < 3; i++) {
        final p = pedidos[i];
        print('   - ID: ${p.id}, Estado: ${p.estado}, Cliente: ${p.cliente}');
      }
    }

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
