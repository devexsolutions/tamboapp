import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../providers/api_pedidos_provider.dart';
import '../models/pedido.dart';
import '../theme/app_theme.dart';
import '../widgets/preparacion_pedido/categorias_buttons_widget.dart';
import '../widgets/preparacion_pedido/escaner_widget.dart';
import '../widgets/preparacion_pedido/lista_productos_widget.dart';
import '../widgets/preparacion_pedido/sustitucion_dialog_widget.dart';
import '../widgets/preparacion_pedido/info_pedido_widget.dart';
import '../widgets/preparacion_pedido/progreso_preparacion_widget.dart';
import '../utils/permissions_helper.dart';
import '../utils/preparacion_utils.dart';
import 'diagnostico_permisos_screen.dart';
import '../services/preparacion_persistence_service.dart';
import '../models/preparacion_estado.dart';
import '../services/barcode_listener_service.dart';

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
    _initializeScanner();
    _startBluetoothListener();
    _persistenceService = PreparacionPersistenceService();
    _cargarEstadosGuardados();
    _scannerController = MobileScannerController();
    if (widget.categoriaInicial != null) {
      _categoriaFiltrada = widget.categoriaInicial;
    }
  }

  @override
  void dispose() {
    BarcodeListenerService.instance.stopListening();
    _scannerController?.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _initializeScanner() async {
    try {
      final hasPermission = await PermissionsHelper.requestCameraPermission();
      if (hasPermission) {
        _scannerController = MobileScannerController();
      }
    } catch (e) {
      debugPrint('Error inicializando escáner: $e');
    }
  }

  void _startBluetoothListener() {
    BarcodeListenerService.instance.startListening((barcode) {
      _procesarCodigoEscaneadoBluetooth(barcode);
    });
  }

  void _procesarCodigoEscaneadoBluetooth(String codigo) {
    debugPrint('🔫 Código desde pistola Bluetooth: $codigo');

    try {
      // Obtener el pedido actual
      final provider = context.read<ApiPedidosProvider>();
      final pedido = provider.pedidos.firstWhere(
        (p) => p.id == widget.pedidoId,
        orElse: () => throw Exception('Pedido no encontrado'),
      );

      // Buscar producto en el pedido
      final producto = pedido.productos.firstWhere(
        (p) => PreparacionUtils.validarCodigoBarras(codigo, p),
        orElse: () => throw Exception('Producto no encontrado'),
      );

      // Marcar como escaneado y actualizar estado
      setState(() {
        _productoSeleccionadoId = producto.id.toString();
      });

      // Mostrar confirmación
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Producto escaneado: ${producto.nombre}'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      // Producto no encontrado
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Producto no encontrado: $codigo'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _cargarEstadosGuardados() async {
    try {
      final estados =
          await _persistenceService.obtenerEstadosPreparacion(widget.pedidoId);
      setState(() {
        _estadosPreparacion = {
          for (var estado in estados) estado.productoId.toString(): estado
        };
      });
    } catch (e) {
      print('Error cargando estados: $e');
    }
  }

  Future<void> _guardarEstadoProducto(String productoId, String estado,
      {double? cantidadNoDisponible}) async {
    try {
      // Primero actualizar en el provider para que la UI se actualice inmediatamente
      final provider = context.read<ApiPedidosProvider>();
      final success = await provider.actualizarEstadoProducto(
        widget.pedidoId,
        productoId,
        estado,
        cantidadNoDisponible: cantidadNoDisponible,
        fechaEscaneo: DateTime.now(),
      );

      if (!success) {
        throw Exception('Error al actualizar estado en el provider');
      }

      // Luego guardar localmente para persistencia
      final estadoPreparacion = PreparacionEstado(
        id: 0,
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

      // Mostrar feedback al usuario
      String mensaje;
      TipoFeedback tipoFeedback;

      switch (estado) {
        case 'despachado':
          mensaje = 'Producto marcado como despachado';
          tipoFeedback = TipoFeedback.exito;
          break;
        case 'no_disponible':
          mensaje = 'Producto marcado como no disponible';
          tipoFeedback = TipoFeedback.advertencia;
          break;
        case 'sustituido':
          mensaje = 'Producto sustituido exitosamente';
          tipoFeedback = TipoFeedback.info;
          break;
        default:
          mensaje = 'Estado del producto actualizado';
          tipoFeedback = TipoFeedback.info;
      }

      PreparacionUtils.mostrarFeedback(
        context,
        mensaje,
        tipoFeedback,
      );
    } catch (e) {
      print('Error guardando estado: $e');

      // Mostrar error al usuario
      PreparacionUtils.mostrarFeedback(
        context,
        'Error al actualizar producto: $e',
        TipoFeedback.error,
      );
    }
  }

  void _scrollToProduct(Producto producto) {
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

  void _procesarCodigoEscaneado(
    BuildContext context,
    ApiPedidosProvider provider,
    Pedido pedido,
    BarcodeCapture capture,
  ) {
    final codigo = capture.barcodes.first.rawValue;
    if (codigo == null) return;

    final producto = pedido.productos.firstWhere(
      (p) => p.codigoBarras == codigo,
      orElse: () => throw Exception('Producto no encontrado'),
    );

    setState(() {
      _productoSeleccionadoId = producto.id.toString();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Producto escaneado: ${producto.nombre}'),
        backgroundColor: Colors.green,
      ),
    );
  }

  BarcodeCapture _createFakeBarcodeCapture(String codigo) {
    return BarcodeCapture(
      barcodes: [
        Barcode(
          rawValue: codigo,
          displayValue: codigo,
          format: BarcodeFormat.unknown,
          type: BarcodeType.unknown,
          calendarEvent: null,
          contactInfo: null,
          driverLicense: null,
          email: null,
          geoPoint: null,
          phone: null,
          sms: null,
          url: null,
          wifi: null,
          corners: [],
        ),
      ],
      image: null,
    );
  }

  void _procesarSimuladorCodigo(
    BuildContext context,
    ApiPedidosProvider provider,
    Pedido pedido,
    String codigo,
    String nombre,
  ) {
    final fakeCapture = _createFakeBarcodeCapture(codigo);
    _procesarCodigoEscaneado(context, provider, pedido, fakeCapture);
  }

  Widget? _buildFloatingActionButton(
      BuildContext context, ApiPedidosProvider provider, Pedido pedido) {
    final totalProductos = pedido.productos.length;
    final productosProcesados = pedido.productos
        .where(
            (p) => p.estaDespachado || p.noEstaDisponible || p.estaSustituido)
        .length;

    // Solo mostrar el botón si:
    // 1. Todos los productos están procesados
    // 2. El pedido NO está ya en estado 'listo_recogida'
    // 3. El pedido NO tiene estado '2' (servido)
    // 4. El pedido NO tiene estado 'preparado' (agregado)
    if (productosProcesados == totalProductos && 
        pedido.estado != 'listo_recogida' && 
        pedido.estado != '2' &&
        pedido.estado != 'preparado') {
      return FloatingActionButton.extended(
        onPressed: () => _completarPreparacion(context, provider, pedido),
        icon: const Icon(Icons.check_circle),
        label: const Text('Completar'),
        backgroundColor: AppTheme.successColor,
      );
    }
    return null;
  }

  Future<void> _completarPreparacion(
      BuildContext context, ApiPedidosProvider provider, Pedido pedido) async {
    try {
      // CORREGIDO: Cambiar 'preparado' por 'listo_recogida' (estado válido)
      await provider.actualizarEstadoPedido(widget.pedidoId, 'listo_recogida');
      if (mounted) {
        setState(() {}); // Forzar reconstrucción para reflejar el nuevo estado
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pedido completado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        //Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al completar pedido: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ApiPedidosProvider>(
      builder: (context, provider, child) {
        Pedido? pedido = provider.pedidos.cast<Pedido?>().firstWhere(
              (p) => p?.id == widget.pedidoId,
              orElse: () => null,
            );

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

              // Tomar SIEMPRE la instancia viva del provider si ya existe
              final pedidoMostrado = provider.pedidos.firstWhere(
                (p) => p.id == pedidoCargado.id,
                orElse: () => pedidoCargado,
              );
              return _buildPedidoContent(context, provider, pedidoMostrado);
            },
          );
        }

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
          // Botón para volver al listado de pedidos
          IconButton(
            icon: const Icon(Icons.list_alt),
            tooltip: 'Volver al listado de pedidos',
            onPressed: () {
              // Usar GoRouter para navegar al home
              context.go('/');
            },
          ),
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
            InfoPedidoWidget(pedido: pedido),
            ProgresoPreparacionWidget(pedido: pedido),
            CategoriasButtonsWidget(
              pedido: pedido,
              categoriaFiltrada: _categoriaFiltrada,
              onCategoriaChanged: (categoria) {
                setState(() {
                  _categoriaFiltrada = categoria;
                });
              },
            ),
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.85,
              child: _mostrarEscaner
                  ? EscanerWidget(
                      pedido: pedido,
                      provider: provider,
                      productoSeleccionadoId: _productoSeleccionadoId,
                      scannerController: _scannerController!,
                      isScanning: _isScanning,
                      onProductoSeleccionadoChanged: (id) {
                        setState(() {
                          _productoSeleccionadoId = id;
                        });
                      },
                      onCodigoEscaneado: _procesarCodigoEscaneado,
                      onSimuladorPressed: _procesarSimuladorCodigo,
                    )
                  : ListaProductosWidget(
                      pedido: pedido,
                      provider: provider,
                      categoriaFiltrada: _categoriaFiltrada,
                      productoActual: _productoActual,
                      modoOptimizado: _modoOptimizado,
                      estadosPreparacion: _estadosPreparacion,
                      pageController: _pageController,
                      onGuardarEstadoProducto:
                          (String productoId, dynamic estado,
                              {double? cantidadNoDisponible}) {
                        _guardarEstadoProducto(productoId, estado.toString(),
                            cantidadNoDisponible: cantidadNoDisponible);
                      },
                      onProductoSeleccionadoChanged: (id) {
                        setState(() {
                          _productoSeleccionadoId = id;
                        });
                      },
                      onMostrarEscanerChanged: (mostrar) {
                        setState(() {
                          _mostrarEscaner = mostrar;
                        });
                      },
                      onMostrarDialogoSustitucion:
                          (context, provider, pedido, producto) {
                        SustitucionDialogWidget.mostrar(
                            context, provider, pedido, producto);
                      },
                      onProductoActualChanged: (producto) {
                        setState(() {
                          _productoActual = producto;
                        });
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton:
          _buildFloatingActionButton(context, provider, pedido),
    );
  }
}
