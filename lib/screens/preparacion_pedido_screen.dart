import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:go_router/go_router.dart';
import 'package:tambo_admin/models/devoluion.dart';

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
import '../services/preparacion_persistence_service.dart';
import '../models/preparacion_estado.dart';
import '../services/barcode_listener_service.dart';
import '../widgets/bultos_modal_widget.dart';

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

class _PreparacionPedidoScreenState extends State<PreparacionPedidoScreen> {
  MobileScannerController? _scannerController;
  bool _isScanning = false;
  String? _productoSeleccionadoId;
  bool _mostrarEscaner = false;
  String? _categoriaFiltrada;
  Producto? _productoActual;
  bool _modoOptimizado = false; // Cambiado de true a false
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

  void _procesarReembolso(BuildContext context, Pedido pedido) {
    print('🔴🔴🔴 INICIO _procesarReembolso - pedidoId: ${widget.pedidoId}');

    // Mostrar diálogo de confirmación
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Procesar reembolso'),
        content: const Text(
            '¿Está seguro que desea procesar un reembolso para este pedido?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext); // Cerrar diálogo de confirmación
              _iniciarNuevaDevolucion(
                  context, pedido); // Llamar con el context de la pantalla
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

  Future<void> _iniciarNuevaDevolucion(
      BuildContext context, Pedido pedido) async {
    print('🔍 INICIO _iniciarNuevaDevolucion - pedidoId: ${pedido.id}');

    final apiPedidosProvider =
        Provider.of<ApiPedidosProvider>(context, listen: false);
    print('✅ Provider obtenido correctamente');

    final productosNoDisponibles =
        pedido.productos.where((p) => p.noEstaDisponible).toList();
    print(
        '🔍 Productos no disponibles encontrados: ${productosNoDisponibles.length}');

    if (productosNoDisponibles.isEmpty) {
      print('⚠️ No hay productos no disponibles');
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Aviso'),
            content: const Text(
                'No hay productos no disponibles para procesar reembolso.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cerrar'),
              ),
            ],
          ),
        );
      }
      print('✅ Diálogo mostrado (no hay productos)');
      return;
    }

    double importeDevolucion = 0.0;
    for (var producto in productosNoDisponibles) {
      importeDevolucion += producto.subtotal;
    }
    final importeEnCentimos = (importeDevolucion * 100).round();

    print('✅ Importe total a devolver: $importeDevolucion €');

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return const Center(child: CircularProgressIndicator());
      },
    );

    try {
      print('🔍 Llamando al endpoint procesarDevolucion...');
      print(
          '📋 Parámetros: pedidoId=${pedido.id}, importeDevolucion=$importeEnCentimos');

      final resultado = await apiPedidosProvider.procesarDevolucion(
        pedidoId: pedido.id,
        importeDevolucion: importeEnCentimos,
        motivo: 'Productos no disponibles durante la preparación',
      );

      if (context.mounted) Navigator.pop(context); // Pop loading dialog

      print('✅ Respuesta recibida de procesarDevolucion: $resultado');

      if (context.mounted) {
        String message;
        String title;
        if (resultado) {
          title = 'Reembolso procesado';
          message = 'El reembolso se ha procesado correctamente.';
        } else {
          title = 'Error en la devolución';
          message = 'Falló el proceso de devolución por un motivo desconocido.';
        }

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cerrar'),
              ),
            ],
          ),
        );
      }
    } catch (error) {
      if (context.mounted) Navigator.pop(context); // Pop loading dialog

      print('❌ Error en procesarDevolucion: $error');
      if (context.mounted) {
        // final message = error is ApiException ? error.message : error.toString();
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Error'),
            content: Text('Error: ${error.toString()}'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cerrar'),
              ),
            ],
          ),
        );
      }
    }
    print('✅ Fin de _iniciarNuevaDevolucion');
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

  Future<void> _recargarPedido() async {
    try {
      final provider = Provider.of<ApiPedidosProvider>(context, listen: false);
      // Usar obtenerPedidoPorId en lugar de getPedidoById
      final pedidoActualizado =
          await provider.obtenerPedidoPorId(widget.pedidoId);

      if (pedidoActualizado != null) {
        // No necesitamos actualizar widget.pedido ya que el Consumer
        // se encargará de reflejar los cambios automáticamente
        setState(() {
          // Forzar reconstrucción del widget
        });
      }
    } catch (e) {
      print('Error al recargar pedido: $e');
    }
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
      // Primero mostrar el modal de bultos
      final bultosGuardados = await BultosModalWidget.mostrar(context, pedido);

      if (bultosGuardados == true) {
        // Recargar el pedido para obtener las observaciones de bultos actualizadas
        final pedidoActualizado =
            await provider.obtenerPedidoPorId(widget.pedidoId);

        if (pedidoActualizado == null) {
          if (mounted) {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Error'),
                content: const Text(
                    'No se pudo obtener la información del pedido actualizado.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Aceptar'),
                  ),
                ],
              ),
            );
          }
          return;
        }

        if (pedidoActualizado.observacionesBultos == null ||
            pedidoActualizado.observacionesBultos!.trim().isEmpty) {
          if (mounted) {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Información requerida'),
                content: const Text(
                    'Debes completar la información de los bultos (observaciones) para poder finalizar la preparación.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Entendido'),
                  ),
                ],
              ),
            );
          }
          return; // Detener la ejecución
        }

        // Solo completar si se guardaron los bultos exitosamente
        await provider.actualizarEstadoPedido(
            widget.pedidoId, 'listo_recogida');
        if (mounted) {
          setState(
              () {}); // Forzar reconstrucción para reflejar el nuevo estado
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pedido completado exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
      // Si no se guardaron los bultos (usuario canceló), no completar la preparación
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Volver al listado de pedidos',
          onPressed: () {
            // Usar GoRouter para navegar al home
            context.go('/');
          },
        ),
        actions: [
          // Nuevo: Añadir producto al pedido
          IconButton(
            icon: const Icon(Icons.add_shopping_cart),
            tooltip: 'Añadir producto',
            onPressed: () => _mostrarDialogoAgregarProducto(context, pedido.id),
          ),
          // Nuevo: Modal de bultos
          IconButton(
            icon: const Icon(Icons.inventory_2),
            tooltip: 'Gestionar bultos',
            onPressed: () => _mostrarModalBultos(context, pedido),
          ),
          // COMENTADO: Botón de cambiar modo
          /*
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
          */
          // COMENTADO: Botón de diagnóstico de permisos
          /*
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
          */
          // COMENTADO: Botón del scanner
          /*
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
          */
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            //InfoPedidoWidget(pedido: pedido),
            InfoPedidoWidget(
              pedido: pedido,
              onProcesarReembolso: _procesarReembolso,
            ),

            ProgresoPreparacionWidget(pedido: pedido),

            // Card de bultos - Mostrar siempre (QUITAR CUALQUIER CONDICIÓN IF)
            _buildBultosCard(context, pedido),
            const SizedBox(height: 16),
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

  Future<void> _mostrarDialogoAgregarProducto(
      BuildContext context, int pedidoId) async {
    final provider = context.read<ApiPedidosProvider>();

    final TextEditingController searchController = TextEditingController();
    final TextEditingController productoIdController = TextEditingController();
    final TextEditingController cantidadController =
        TextEditingController(text: '1');

    List<Map<String, dynamic>> resultados = [];
    bool buscando = false;
    String? error;
    int? seleccionadoId;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setState) {
          Future<void> doBuscar() async {
            final q = searchController.text.trim();
            if (q.isEmpty) return;

            setState(() {
              buscando = true;
              error = null;
            });
            try {
              final res = await provider.buscarProductos(q);
              setState(() {
                resultados = res;
              });
            } catch (e) {
              setState(() {
                error = 'Error buscando productos: $e';
                resultados = [];
              });
            } finally {
              setState(() {
                buscando = false;
              });
            }
          }

          return Dialog(
            insetPadding:
                EdgeInsets.zero, // Sin padding para ocupar toda la pantalla
            child: Container(
              width: MediaQuery.of(ctx).size.width,
              height: MediaQuery.of(ctx).size.height,
              decoration: const BoxDecoration(
                color: Colors.white,
              ),
              child: Column(
                children: [
                  // Header del modal con botón cerrar
                  Container(
                    padding: EdgeInsets.only(
                      top: MediaQuery.of(ctx).padding.top + 8,
                      left: 16,
                      right: 16,
                      bottom: 16,
                    ),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        bottom: BorderSide(color: Colors.grey, width: 0.5),
                      ),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          icon: const Icon(Icons.close),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Añadir producto',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Contenido scrolleable
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(
                            controller: searchController,
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              labelText: 'Buscar por nombre o EAN',
                              hintText: 'Ej: leche 1L o 841026190...',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.clear),
                                tooltip: 'Limpiar',
                                onPressed: () {
                                  setState(() {
                                    searchController.clear();
                                    resultados = [];
                                    error = null;
                                  });
                                },
                              ),
                              border: const OutlineInputBorder(),
                            ),
                            onSubmitted: (_) => doBuscar(),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              ElevatedButton.icon(
                                onPressed: buscando ? null : doBuscar,
                                icon: const Icon(Icons.search),
                                label: const Text('Buscar'),
                              ),
                              const SizedBox(width: 12),
                              if (buscando)
                                const Expanded(
                                    child: LinearProgressIndicator()),
                            ],
                          ),
                          if (error != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              error!,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ],
                          if (resultados.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            const Text(
                              'Resultados',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            SizedBox(
                              height:
                                  300, // Altura fija para la lista de resultados
                              child: ListView.builder(
                                itemCount: resultados.length,
                                itemBuilder: (c, i) {
                                  final p = resultados[i];
                                  // Usar el mismo campo para ambas operaciones
                                  final pidRaw = p[
                                      'id_producto']; // Cambiar de p['id'] a p['id_producto']
                                  final pid = pidRaw is int
                                      ? pidRaw
                                      : int.tryParse('$pidRaw');
                                  final seleccionado = seleccionadoId != null &&
                                      pid != null &&
                                      seleccionadoId == pid;

                                  return Container(
                                    margin: EdgeInsets.only(
                                      bottom: 8,
                                      left: seleccionado ? 8 : 0,
                                      right: seleccionado ? 8 : 0,
                                    ),
                                    decoration: seleccionado
                                        ? BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                              color: Theme.of(context)
                                                  .primaryColor,
                                              width: 2,
                                            ),
                                            color: Theme.of(context)
                                                .primaryColor
                                                .withOpacity(0.1),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Theme.of(context)
                                                    .primaryColor
                                                    .withOpacity(0.3),
                                                blurRadius: 8,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          )
                                        : BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            border: Border.all(
                                              color:
                                                  Colors.grey.withOpacity(0.3),
                                              width: 1,
                                            ),
                                          ),
                                    child: ListTile(
                                      dense: true,
                                      title: Text(
                                        '${p['texto_web'] ?? ''}',
                                        style: TextStyle(
                                          fontWeight: seleccionado
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                          color: seleccionado
                                              ? Theme.of(context).primaryColor
                                              : null,
                                        ),
                                      ),
                                      subtitle: Text(
                                        'Código: ${p['codigo_barras'] ?? p['referencia'] ?? '-'} • ID: ${p['id_producto']}',
                                        style: TextStyle(
                                          color: seleccionado
                                              ? Theme.of(context)
                                                  .primaryColor
                                                  .withOpacity(0.8)
                                              : Colors.grey[600],
                                        ),
                                      ),
                                      trailing: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: seleccionado
                                              ? Theme.of(context).primaryColor
                                              : Colors.grey.withOpacity(0.2),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          '€${p['precio'] ?? '0.00'}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: seleccionado
                                                ? Colors.white
                                                : Colors.black87,
                                          ),
                                        ),
                                      ),
                                      onTap: () {
                                        setState(() {
                                          final pidRaw = p['id_producto'];
                                          final pid = pidRaw is int
                                              ? pidRaw
                                              : int.tryParse('$pidRaw');
                                          seleccionadoId = pid;
                                          productoIdController.text = '$pid';
                                        });
                                      },
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          TextField(
                            controller: cantidadController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Cantidad',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Botones en la parte inferior
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        top: BorderSide(color: Colors.grey, width: 0.5),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text('Cancelar'),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.icon(
                          icon: const Icon(Icons.add),
                          label: const Text('Añadir'),
                          onPressed: () async {
                            final id =
                                int.tryParse(productoIdController.text.trim());
                            final qty =
                                double.tryParse(cantidadController.text.trim());

                            if (id == null || qty == null || qty <= 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        'Introduce un ID y una cantidad válidos')),
                              );
                              return;
                            }

                            try {
                              await provider.agregarProductoAPedido(
                                pedidoId: pedidoId,
                                idProducto: id,
                                cantidad: qty,
                              );

                              Navigator.of(ctx).pop();

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content:
                                        Text('Producto añadido al pedido')),
                              );
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error al añadir: $e')),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        });
      },
    );
  }

  Future<void> _mostrarModalBultos(BuildContext context, Pedido pedido) async {
    try {
      final resultado = await BultosModalWidget.mostrar(context, pedido);
      if (resultado == true) {
        // Recargar el pedido desde el backend para obtener los datos actualizados
        await _recargarPedido();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bultos actualizados correctamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al actualizar bultos: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
