import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:intl/intl.dart';
import '../providers/api_pedidos_provider.dart';
import '../models/pedido.dart';
import '../theme/app_theme.dart';
import '../widgets/producto_preparacion_card.dart';
import '../widgets/marcado_rapido_widget.dart';
import '../widgets/navegacion_inteligente_widget.dart';
import '../utils/permissions_helper.dart';
import '../utils/preparacion_utils.dart';
import 'diagnostico_permisos_screen.dart';
import '../services/preparacion_persistence_service.dart';
import '../models/preparacion_estado.dart';

class PreparacionPedidoScreen extends StatefulWidget {
  final int pedidoId;
  final String? categoriaInicial;

  const PreparacionPedidoScreen({
    super.key,
    required this.pedidoId,
    this.categoriaInicial,
  });

  @override
  State<PreparacionPedidoScreen> createState() =>
      _PreparacionPedidoScreenState();
}

class _PreparacionPedidoScreenState extends State<PreparacionPedidoScreen> {
  MobileScannerController? _scannerController;
  bool _isScanning = false;
  String? _productoSeleccionadoId;
  bool _mostrarEscaner = false;
  String? _categoriaFiltrada;
  Producto? _productoActual;
  bool _modoOptimizado = true;
  final PageController _pageController = PageController();
  late PreparacionPersistenceService _persistenceService;
  Map<String, PreparacionEstado> _estadosPreparacion = {};

  @override
  void initState() {
    super.initState();
    _persistenceService = PreparacionPersistenceService();
    _cargarEstadosGuardados();
    _scannerController = MobileScannerController();
    // Establecer categoría inicial si se proporciona
    if (widget.categoriaInicial != null) {
      _categoriaFiltrada = widget.categoriaInicial;
    }
  }

  @override
  void dispose() {
    _scannerController?.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _cargarEstadosGuardados() async {
    try {
      final estados = await _persistenceService.obtenerEstadosPreparacion(widget.pedidoId);
      setState(() {
        _estadosPreparacion = {for (var estado in estados) estado.productoId.toString(): estado};
      });
    } catch (e) {
      print('Error cargando estados: $e');
    }
  }

  Future<void> _guardarEstadoProducto(String productoId, String estado, {double? cantidadNoDisponible}) async {
    try {
      final estadoPreparacion = PreparacionEstado(
        id: 0, // Se asignará automáticamente en la base de datos
        pedidoId: widget.pedidoId,
        productoId: int.parse(productoId),
        estado: estado,
        importeAfectado: cantidadNoDisponible ?? 0.0,
        timestamp: DateTime.now(),
      );
      
      await _persistenceService.guardarEstadoProducto(estadoPreparacion);
      
      setState(() {
        _estadosPreparacion[productoId] = estadoPreparacion;
      });
    } catch (e) {
      print('Error guardando estado: $e');
    }
  }

  // Métodos optimizados
  void _scrollToProduct(Producto producto) {
    // Implementar scroll al producto específico
    // Por ahora, simplemente actualizar el estado
    setState(() {
      _productoActual = producto;
    });
  }

  void _avanzarSiguienteProducto() {
    if (_modoOptimizado && _categoriaFiltrada != null) {
      final pedido = context
          .read<ApiPedidosProvider>()
          .pedidos
          .firstWhere((p) => p.id == widget.pedidoId);
      final siguiente = PreparacionUtils.obtenerSiguienteProducto(
        pedido.productos,
        categoriaActual: _categoriaFiltrada,
      );
      if (siguiente != null) {
        setState(() {
          _productoActual = siguiente;
        });
        _scrollToProduct(siguiente);
      }
    }
  }

  void _marcarMultiplesProductos(
    ApiPedidosProvider provider,
    Pedido pedido,
    List<Producto> productos,
  ) async {
    final productosIds = productos.map((p) => p.id.toString()).toList();
    final success = await PreparacionUtils.marcarMultiplesProductos(
      provider,
      pedido.id,
      productosIds,
      'despachado',
    );

    if (success) {
      PreparacionUtils.mostrarFeedback(
        context,
        'Productos marcados como despachados',
        TipoFeedback.exito,
      );
    } else {
      PreparacionUtils.mostrarFeedback(
        context,
        'Error al marcar algunos productos',
        TipoFeedback.error,
      );
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ApiPedidosProvider>(
      builder: (context, provider, child) {
        // Buscar el pedido en la lista local del provider primero
        Pedido? pedido = provider.pedidos.cast<Pedido?>().firstWhere(
              (p) => p?.id == widget.pedidoId,
              orElse: () => null,
            );

        // Si no se encuentra localmente, usar FutureBuilder para cargarlo
        if (pedido == null) {
          return FutureBuilder<Pedido?>(
            future: provider.obtenerPedidoPorId(widget.pedidoId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Scaffold(
                  appBar: AppBar(title: const Text('Cargando...')),
                  body: const Center(child: CircularProgressIndicator()),
                );
              }

              if (snapshot.hasError) {
                return Scaffold(
                  appBar: AppBar(title: const Text('Error')),
                  body: Center(
                    child: Text('Error al cargar el pedido: ${snapshot.error}'),
                  ),
                );
              }

              final pedidoCargado = snapshot.data;
              if (pedidoCargado == null) {
                return Scaffold(
                  appBar: AppBar(title: const Text('Pedido no encontrado')),
                  body: const Center(child: Text('El pedido no existe')),
                );
              }

              return _buildPedidoContent(context, provider, pedidoCargado);
            },
          );
        }

        // Si se encuentra localmente, construir directamente con el pedido actualizado
        return _buildPedidoContent(context, provider, pedido);
      },
    );
  }

  Widget _buildPedidoContent(
      BuildContext context, ApiPedidosProvider provider, Pedido pedido) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Preparar ${pedido.id}'),
        actions: [
          // Botón para alternar modo optimizado
          IconButton(
            icon: Icon(_modoOptimizado ? Icons.speed : Icons.view_list),
            tooltip: _modoOptimizado ? 'Modo Clásico' : 'Modo Optimizado',
            onPressed: () {
              setState(() {
                _modoOptimizado = !_modoOptimizado;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(_modoOptimizado
                      ? 'Modo optimizado activado'
                      : 'Modo clásico activado'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const DiagnosticoPermisosScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(_mostrarEscaner ? Icons.list : Icons.qr_code_scanner),
            onPressed: () async {
              if (!_mostrarEscaner) {
                final hasPermission =
                    await PermissionsHelper.requestCameraPermissionWithDialog(
                        context);
                if (!hasPermission) return;
              }
              setState(() {
                _mostrarEscaner = !_mostrarEscaner;
              });
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Información del pedido - OCULTO
            _buildInfoPedido(pedido),
            // Progreso de preparación - OCULTO
            _buildProgresoPreparacion(pedido),
            // Botones de categorías - OCULTO
            _buildCategoriasButtons(pedido),
            // Escáner o lista de productos - PANTALLA COMPLETA
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.85,
              child: _mostrarEscaner
                  ? _buildEscaner(context, provider, pedido)
                  : _buildListaProductos(context, provider, pedido),
            ),
          ],
        ),
      ),
      floatingActionButton:
          _buildFloatingActionButton(context, provider, pedido),
    );
  }

  Widget _buildInfoPedido(Pedido pedido) {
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
          Text(
            pedido.fechaEntregaEstimada != null
                ? 'Entrega: ${DateFormat('dd/MM/yyyy HH:mm').format(pedido.fechaEntregaEstimada!)}'
                : 'Entrega: Sin fecha programada',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildProgresoPreparacion(Pedido pedido) {
    final totalProductos = pedido.productos.length;

    // Productos servidos (despachados o sustituidos)
    final productosServidos = pedido.productos
        .where((p) => p.estaDespachado || p.estaSustituido)
        .length;

    // Productos no disponibles
    final productosNoDisponibles =
        pedido.productos.where((p) => p.noEstaDisponible).length;

    // Total procesados (servidos + no disponibles)
    final productosProcesados = productosServidos + productosNoDisponibles;

    final progreso =
        totalProductos > 0 ? productosProcesados / totalProductos : 0.0;

    // Determinar el estado del pedido
    final bool pedidoCompleto = productosProcesados == totalProductos;
    final bool parcialmenteServido =
        pedidoCompleto && productosNoDisponibles > 0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progreso de preparación',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$productosProcesados/$totalProductos',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: parcialmenteServido
                              ? AppTheme.warningColor
                              : pedidoCompleto
                                  ? AppTheme.successColor
                                  : AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  if (parcialmenteServido)
                    Text(
                      'Servidos: $productosServidos',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                            fontSize: 10,
                          ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Stack(
            children: [
              // Barra de progreso principal
              LinearProgressIndicator(
                value: progreso,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(
                  parcialmenteServido
                      ? AppTheme.warningColor
                      : pedidoCompleto
                          ? AppTheme.successColor
                          : AppTheme.primaryColor,
                ),
              ),
              // Indicador adicional para productos servidos si hay no disponibles
              if (parcialmenteServido && productosServidos > 0)
                LinearProgressIndicator(
                  value: productosServidos / totalProductos,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.successColor.withOpacity(0.7),
                  ),
                ),
            ],
          ),

          // Leyenda explicativa si hay productos no disponibles
          if (parcialmenteServido) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppTheme.successColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'Servidos ($productosServidos)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(width: 12),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppTheme.errorColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'No disponibles ($productosNoDisponibles)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCategoriasButtons(Pedido pedido) {
    // Agrupar productos por categoría
    final Map<String, List<Producto>> productosPorCategoria = {};
    for (final producto in pedido.productos) {
      final categoria = producto.categoria ?? 'Sin categoría';
      if (!productosPorCategoria.containsKey(categoria)) {
        productosPorCategoria[categoria] = [];
      }
      productosPorCategoria[categoria]!.add(producto);
    }

    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Categorías de productos',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2.5,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: productosPorCategoria.length,
            itemBuilder: (context, index) {
              final categoria = productosPorCategoria.keys.elementAt(index);
              final productos = productosPorCategoria[categoria]!;
              // Productos servidos (despachados o sustituidos)
              final servidos = productos
                  .where((p) => p.estaDespachado || p.estaSustituido)
                  .length;

              // Productos no disponibles
              final noDisponibles =
                  productos.where((p) => p.noEstaDisponible).length;

              // Total procesados
              final completados = servidos + noDisponibles;
              final total = productos.length;

              return _buildCategoriaButton(
                  categoria, servidos, noDisponibles, total);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriaButton(
      String categoria, int servidos, int noDisponibles, int total) {
    final procesados = servidos + noDisponibles;
    final isCompleted = procesados == total;
    final isParcialmenteServido = isCompleted && noDisponibles > 0;
    final isSelected = _categoriaFiltrada == categoria;
    final progress = total > 0 ? procesados / total : 0.0;

    return Container(
      decoration: BoxDecoration(
        color: isSelected
            ? _getCategoriaColor(categoria).withOpacity(0.1)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected
              ? _getCategoriaColor(categoria)
              : isParcialmenteServido
                  ? AppTheme.warningColor
                  : isCompleted
                      ? AppTheme.successColor
                      : Colors.grey[300]!,
          width: isSelected || isCompleted ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            setState(() {
              if (_categoriaFiltrada == categoria) {
                // Si ya está filtrada esta categoría, quitar filtro
                _categoriaFiltrada = null;
              } else {
                // Filtrar por esta categoría
                _categoriaFiltrada = categoria;
              }
            });
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    // Icono de la categoría
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _getCategoriaColor(categoria).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        _getCategoriaIcon(categoria),
                        color: _getCategoriaColor(categoria),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Nombre de la categoría
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            categoria,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          // Barra de progreso mini
                          LinearProgressIndicator(
                            value: progress,
                            backgroundColor: Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isParcialmenteServido
                                  ? AppTheme.warningColor
                                  : isCompleted
                                      ? AppTheme.successColor
                                      : _getCategoriaColor(categoria),
                            ),
                            minHeight: 3,
                          ),
                        ],
                      ),
                    ),
                    // Contador
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isParcialmenteServido
                            ? AppTheme.warningColor
                            : isCompleted
                                ? AppTheme.successColor
                                : Colors.grey[400],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$procesados/$total',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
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
    switch (categoria.toLowerCase()) {
      case 'lácteos y huevos':
        return Icons.egg_outlined;
      case 'frutas y verduras':
        return Icons.apple_outlined;
      case 'carnes y pescados':
        return Icons.restaurant_outlined;
      case 'panadería y bollería':
        return Icons.bakery_dining_outlined;
      case 'bebidas':
        return Icons.local_drink_outlined;
      case 'alimentación seca':
        return Icons.grain_outlined;
      case 'conservas':
        return Icons.inventory_2_outlined;
      case 'aceites y vinagres':
        return Icons.water_drop_outlined;
      case 'limpieza':
        return Icons.cleaning_services_outlined;
      case 'higiene':
        return Icons.soap_outlined;
      default:
        return Icons.shopping_basket_outlined;
    }
  }

  Color _getCategoriaColor(String categoria) {
    switch (categoria.toLowerCase()) {
      case 'lácteos y huevos':
        return Colors.blue;
      case 'frutas y verduras':
        return Colors.green;
      case 'carnes y pescados':
        return Colors.red;
      case 'panadería y bollería':
        return Colors.orange;
      case 'bebidas':
        return Colors.cyan;
      case 'alimentación seca':
        return Colors.brown;
      case 'conservas':
        return Colors.purple;
      case 'aceites y vinagres':
        return Colors.amber;
      case 'limpieza':
        return Colors.teal;
      case 'higiene':
        return Colors.pink;
      default:
        return Colors.grey;
    }
  }

  Widget _buildEscaner(
      BuildContext context, ApiPedidosProvider provider, Pedido pedido) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        children: [
          if (_productoSeleccionadoId != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info, color: Colors.blue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Escanea el código del producto seleccionado',
                      style: TextStyle(color: Colors.blue[700]),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _productoSeleccionadoId = null;
                      });
                    },
                    child: const Text('Cancelar'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Simulador de códigos para testing
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.science, color: Colors.green[700]),
                    const SizedBox(width: 8),
                    Text(
                      'Simulador de Códigos (Testing)',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildSimuladorButton(context, provider, pedido,
                        '8411700026139', 'Leche Central Lechera'),
                    _buildSimuladorButton(context, provider, pedido,
                        '2303800001368', 'Plátanos de Canarias'),
                    _buildSimuladorButton(context, provider, pedido,
                        '1234567890123', 'Pechuga de Pollo'),
                    _buildSimuladorButton(context, provider, pedido,
                        '7501000123456', 'Pan Bimbo'),
                    _buildSimuladorButton(context, provider, pedido,
                        '3033710065967', 'Yogur Danone'),
                    _buildSimuladorButton(context, provider, pedido,
                        '9999999999999', 'Código Inexistente'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: MobileScanner(
                controller: _scannerController,
                onDetect: (capture) {
                  if (!_isScanning) {
                    _isScanning = true;
                    _procesarCodigoEscaneado(
                        context, provider, pedido, capture);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListaProductos(
      BuildContext context, ApiPedidosProvider provider, Pedido pedido) {
    // Filtrar productos por categoría si hay filtro activo
    final productosFiltrados = _categoriaFiltrada != null
        ? PreparacionUtils.obtenerProductosPorCategoria(
            pedido.productos, _categoriaFiltrada)
        : pedido.productos;

    // Calcular estadísticas optimizadas
    final estadisticas =
        PreparacionUtils.calcularEstadisticasPreparacion(pedido.productos);

    return Column(
      children: [
        // Widget de navegación inteligente
        if (_modoOptimizado)
          NavegacionInteligenteWidget(
            pedido: pedido,
            categoriaActual: _categoriaFiltrada,
            onCategoriaSeleccionada: (categoria) {
              setState(() {
                _categoriaFiltrada = categoria;
              });
            },
            onProductoSeleccionado: (producto) {
              setState(() {
                _productoActual = producto;
                _categoriaFiltrada = producto.categoria;
              });
              // Scroll al producto seleccionado
              _scrollToProduct(producto);
            },
            onMostrarTodos: () {
              setState(() {
                _categoriaFiltrada = null;
                _productoActual = null;
              });
            },
          ),

        // Widget de marcado rápido
        if (_modoOptimizado && productosFiltrados.isNotEmpty)
          MarcadoRapidoWidget(
            pedido: pedido,
            provider: provider,
            onProductoSeleccionado: (producto) {
              setState(() {
                _productoActual = producto;
              });
              _scrollToProduct(producto);
            },
          ),

        // Mostrar filtro activo si existe (modo clásico)
        if (!_modoOptimizado && _categoriaFiltrada != null)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _getCategoriaColor(_categoriaFiltrada!).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border:
                  Border.all(color: _getCategoriaColor(_categoriaFiltrada!)),
            ),
            child: Row(
              children: [
                Icon(
                  _getCategoriaIcon(_categoriaFiltrada!),
                  color: _getCategoriaColor(_categoriaFiltrada!),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Mostrando: $_categoriaFiltrada',
                    style: TextStyle(
                      color: _getCategoriaColor(_categoriaFiltrada!),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _categoriaFiltrada = null;
                    });
                  },
                  child: const Text('Mostrar todos'),
                ),
              ],
            ),
          ),

        // Lista de productos optimizada
        Expanded(
          child: ListView.builder(
            controller: _pageController,
            padding: const EdgeInsets.all(16),
            itemCount: productosFiltrados.length,
            itemBuilder: (context, index) {
              final producto = productosFiltrados[index];
              final isSelected = _productoActual?.id == producto.id;

              return Container(
                margin: EdgeInsets.only(
                  bottom: 8,
                  left: isSelected ? 8 : 0,
                  right: isSelected ? 8 : 0,
                ),
                decoration: isSelected
                    ? BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.primaryColor,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryColor.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      )
                    : null,
                child: ProductoPreparacionCard(
                  producto: producto,
                  estadoGuardado: _estadosPreparacion[producto.id.toString()],
                  onEstadoChanged: (productoId, estado, {double? importeAfectado, String? comentario}) {
                    _guardarEstadoProducto(
                      productoId.toString(),
                      estado,
                      cantidadNoDisponible: importeAfectado,
                    );
                  },
                  onEscanear: () async {
                    final hasPermission = await PermissionsHelper
                        .requestCameraPermissionWithDialog(context);
                    if (!hasPermission) return;

                    setState(() {
                      _productoSeleccionadoId = producto.id.toString();
                      _mostrarEscaner = true;
                    });
                  },
                  onSustituir: () {
                    _mostrarDialogoSustitucion(
                        context, provider, pedido, producto);
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget? _buildFloatingActionButton(
      BuildContext context, ApiPedidosProvider provider, Pedido pedido) {
    final todosDespachados = pedido.productos.every(
      (p) => p.estaDespachado || p.estaSustituido || p.noEstaDisponible,
    );

    if (!todosDespachados) return null;

    return FloatingActionButton.extended(
      onPressed: () {
        _completarPreparacion(context, provider, pedido);
      },
      icon: const Icon(Icons.check),
      label: const Text('Completar'),
      backgroundColor: AppTheme.successColor,
    );
  }

  void _procesarCodigoEscaneado(
    BuildContext context,
    ApiPedidosProvider provider,
    Pedido pedido,
    BarcodeCapture capture,
  ) {
    final codigo = capture.barcodes.first.rawValue;
    if (codigo == null || codigo.isEmpty) {
      _isScanning = false;
      return;
    }

    print('📷 Código escaneado: $codigo'); // Debug

    // Si hay un producto seleccionado, verificar que coincida
    if (_productoSeleccionadoId != null) {
      final producto = pedido.productos.firstWhere(
        (p) => p.id.toString() == _productoSeleccionadoId,
      );

      // Verificar si el código coincide exactamente con el producto
      if (producto.codigoBarras == codigo) {
        // ✅ Código correcto
        _marcarProductoDespachado(provider, pedido, producto,
            codigoEscaneado: codigo);
        _mostrarExitoEscaneo(context, producto, codigo);
        setState(() {
          _productoSeleccionadoId = null;
          _mostrarEscaner = false;
        });
      } else {
        // ❌ Código incorrecto
        _mostrarErrorCodigoIncorrecto(context, producto, codigo);
      }
    } else {
      // Buscar producto por código de barras en todo el pedido
      final productoEncontrado = pedido.productos
          .where(
            (p) => p.codigoBarras == codigo,
          )
          .firstOrNull;

      if (productoEncontrado != null) {
        // ✅ Producto encontrado
        if (productoEncontrado.estaPendiente) {
          _marcarProductoDespachado(provider, pedido, productoEncontrado,
              codigoEscaneado: codigo);
          _mostrarExitoEscaneo(context, productoEncontrado, codigo);
        } else {
          // Producto ya procesado
          _mostrarProductoYaProcesado(context, productoEncontrado);
        }
      } else {
        // ❌ Producto no encontrado
        _mostrarProductoNoEncontrado(context, codigo);
      }
    }

    _isScanning = false;
  }

  void _mostrarExitoEscaneo(
      BuildContext context, Producto producto, String codigo) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    '✅ Producto escaneado correctamente',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(producto.nombre ??
                      producto.detalles ??
                      'Producto sin nombre'),
                  Text('Código: $codigo', style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.successColor,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _mostrarErrorCodigoIncorrecto(
      BuildContext context, Producto producto, String codigo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.error, color: AppTheme.errorColor),
            const SizedBox(width: 8),
            const Text('Código Incorrecto'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
                'El código escaneado no corresponde al producto seleccionado.'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Producto esperado:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(producto.nombre ??
                      producto.detalles ??
                      'Producto sin nombre'),
                  if (producto.codigoBarras != null)
                    Text('Código esperado: ${producto.codigoBarras}'),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Código escaneado:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(codigo),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Intentar de nuevo'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _productoSeleccionadoId = null;
                _mostrarEscaner = false;
              });
            },
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  void _mostrarProductoYaProcesado(BuildContext context, Producto producto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('ℹ️ Producto ya procesado'),
                  Text(producto.nombre ??
                      producto.detalles ??
                      'Producto sin nombre'),
                  Text('Estado: ${producto.estadoPreparacion}'),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.infoColor,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _mostrarProductoNoEncontrado(BuildContext context, String codigo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.search_off, color: AppTheme.warningColor),
            const SizedBox(width: 8),
            const Text('Producto No Encontrado'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
                'El código escaneado no corresponde a ningún producto de este pedido.'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Código escaneado:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(codigo, style: const TextStyle(fontFamily: 'monospace')),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Verifica que el producto pertenece a este pedido o escanea un código diferente.',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Intentar de nuevo'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _mostrarEscaner = false;
              });
            },
            child: const Text('Cerrar escáner'),
          ),
        ],
      ),
    );
  }

  void _marcarProductoDespachado(
    ApiPedidosProvider provider,
    Pedido pedido,
    Producto producto, {
    String? codigoEscaneado,
  }) async {
    final success = await provider.actualizarEstadoProducto(
      pedido.id,
      producto.id.toString(),
      'despachado',
      codigoBarras: codigoEscaneado,
      fechaEscaneo: DateTime.now(),
    );

    if (success) {
      // Mostrar feedback visual
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              '✅ ${producto.nombre ?? producto.detalles} marcado como despachado'),
          backgroundColor: AppTheme.successColor,
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      // Mostrar error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error al marcar producto como despachado'),
          backgroundColor: AppTheme.errorColor,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _marcarProductoNoDisponible(
    ApiPedidosProvider provider,
    Pedido pedido,
    Producto producto,
  ) {
    String observaciones = '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Producto no disponible'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                '¿Confirmas que ${producto.nombre ?? producto.detalles ?? 'este producto'} no está disponible?'),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Observaciones (opcional)',
                hintText: 'Motivo de la no disponibilidad...',
              ),
              maxLines: 3,
              onChanged: (value) {
                observaciones = value;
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
            onPressed: () async {
              final success = await provider.actualizarEstadoProducto(
                pedido.id,
                producto.id.toString(),
                'no_disponible',
                observaciones: observaciones.isNotEmpty
                    ? observaciones
                    : 'Producto no disponible en stock',
              );

              Navigator.pop(context);

              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        '✅ ${producto.nombre ?? producto.detalles} marcado como no disponible'),
                    backgroundColor: AppTheme.warningColor,
                    duration: const Duration(seconds: 2),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content:
                        Text('❌ Error al marcar producto como no disponible'),
                    backgroundColor: AppTheme.errorColor,
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoSustitucion(
    BuildContext context,
    ApiPedidosProvider provider,
    Pedido pedido,
    Producto producto,
  ) {
    final nombreController = TextEditingController();
    final skuController = TextEditingController();
    final observacionesController = TextEditingController();

    // Controlador para el escáner de códigos de barras
    final scannerController = MobileScannerController();
    bool isScanning = false;
    bool showScanner = false;
    bool isLoading = false;
    String? errorMessage;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Sustituir Producto'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Producto original:',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    producto.detalles ?? producto.nombre ?? 'Sin nombre',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  
                  if (errorMessage != null)
                    Container(
                      padding: const EdgeInsets.all(8),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red[200]!),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline, color: Colors.red[700], size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              errorMessage!,
                              style: TextStyle(color: Colors.red[700], fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  
                  TextField(
                    controller: nombreController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre del producto sustituto *',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      if (errorMessage != null) {
                        setState(() {
                          errorMessage = null;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: skuController,
                          decoration: const InputDecoration(
                            labelText: 'SKU del producto sustituto',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.qr_code_scanner),
                        onPressed: () async {
                          // Solicitar permisos de cámara si es necesario
                          final hasPermission = await PermissionsHelper
                              .requestCameraPermissionWithDialog(context);
                          if (!hasPermission) return;

                          setState(() {
                            showScanner = true;
                            isScanning = true;
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  
                  TextField(
                    controller: observacionesController,
                    decoration: const InputDecoration(
                      labelText: 'Observaciones',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),
                  
                  if (showScanner) ..[
                    const SizedBox(height: 16),
                    Container(
                      height: 200,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: MobileScanner(
                          controller: scannerController,
                          onDetect: (capture) {
                            if (!isScanning) return;
                            
                            final List<Barcode> barcodes = capture.barcodes;
                            if (barcodes.isNotEmpty) {
                              final barcode = barcodes.first;
                              if (barcode.rawValue != null) {
                                setState(() {
                                  skuController.text = barcode.rawValue!;
                                  showScanner = false;
                                  isScanning = false;
                                });
                                scannerController.stop();
                              }
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () {
                            setState(() {
                              showScanner = false;
                              isScanning = false;
                            });
                            scannerController.stop();
                          },
                          child: const Text('Cancelar escaneo'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isLoading ? null : () {
                  scannerController.dispose();
                  Navigator.pop(context);
                },
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: isLoading ? null : () async {
                  if (nombreController.text.trim().isEmpty) {
                    setState(() {
                      errorMessage = 'El nombre del producto sustituto es obligatorio';
                    });
                    return;
                  }
                  
                  setState(() {
                    isLoading = true;
                    errorMessage = null;
                  });
                  
                  try {
                    final success = await provider.actualizarEstadoProducto(
                      pedido.id,
                      producto.id.toString(),
                      'sustituido',
                      productoSustitutoNombre: nombreController.text.trim(),
                      productoSustitutoSku: skuController.text.trim().isEmpty 
                          ? null 
                          : skuController.text.trim(),
                      observaciones: observacionesController.text.trim().isEmpty 
                          ? null 
                          : observacionesController.text.trim(),
                      fechaEscaneo: DateTime.now(),
                    );
                    
                    if (success) {
                      scannerController.dispose();
                      Navigator.pop(context);
                      
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Producto sustituido: ${nombreController.text}',
                          ),
                          backgroundColor: Colors.orange,
                          duration: const Duration(seconds: 3),
                        ),
                      );
                    } else {
                      setState(() {
                        errorMessage = 'Error al procesar la sustitución';
                        isLoading = false;
                      });
                    }
                  } catch (e) {
                    setState(() {
                      errorMessage = 'Error: $e';
                      isLoading = false;
                    });
                  }
                },
                child: isLoading 
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Sustituir'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _completarPreparacion(
    BuildContext context,
    ApiPedidosProvider provider,
    Pedido pedido,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Completar preparación'),
        content: const Text(
          '¿Confirmas que la preparación del pedido está completa? '
          'El pedido pasará al siguiente estado.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final nuevoEstado = pedido.tipoEntrega == 'recogida_tienda'
                  ? 'listo_recogida'
                  : 'en_reparto';

              provider.actualizarEstadoPedido(pedido.id, nuevoEstado);
              Navigator.pop(context);
              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content:
                      Text('Pedido completado y marcado como $nuevoEstado'),
                  backgroundColor: AppTheme.successColor,
                ),
              );
            },
            child: const Text('Completar'),
          ),
        ],
      ),
    );
  }

  Widget _buildSimuladorButton(
      BuildContext context,
      ApiPedidosProvider provider,
      Pedido pedido,
      String codigo,
      String nombre) {
    return ElevatedButton(
      onPressed: () {
        // Simular escaneo del código
        final fakeCapture = _createFakeBarcodeCapture(codigo);
        _procesarCodigoEscaneado(context, provider, pedido, fakeCapture);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green[100],
        foregroundColor: Colors.green[800],
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            codigo,
            style: const TextStyle(
              fontSize: 10,
              fontFamily: 'monospace',
            ),
          ),
          Text(
            nombre,
            style: const TextStyle(fontSize: 8),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  BarcodeCapture _createFakeBarcodeCapture(String codigo) {
    // Crear un BarcodeCapture simulado para testing
    // Nota: Esta es una implementación simplificada para testing
    return BarcodeCapture(
      barcodes: [
        Barcode(
          rawValue: codigo,
          format: BarcodeFormat.ean13,
          type: BarcodeType.text,
          displayValue: codigo,
        ),
      ],
      image: null,
    );
  }
}
