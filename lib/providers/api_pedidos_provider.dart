import 'package:flutter/foundation.dart';
import 'dart:async'; // NUEVO: Para Timer
import '../models/pedido.dart';
import '../models/preparacion_estado.dart';
import '../services/api_service.dart';
import '../services/preparacion_persistence_service.dart';

class ApiPedidosProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final PreparacionPersistenceService _persistenceService =
      PreparacionPersistenceService();

  List<Pedido> _pedidos = [];
  List<Pedido> _pedidosFiltrados = [];
  bool _isLoading = false;
  bool _isLoadingMore = false; // NUEVO: Para indicar carga de más elementos
  String? _error;

  // Cache de categorías
  Map<int, String> _categoriasCache = {};
  bool _categoriasLoaded = false;

  // NUEVO: Variables para debouncing y caché
  Timer? _debounceTimer;
  final Duration _debounceDelay = Duration(milliseconds: 500);
  final int _minSearchLength = 3;

  // NUEVO: Caché de búsquedas
  Map<String, List<Pedido>> _searchCache = {};
  DateTime? _lastCacheUpdate;
  final Duration _cacheExpiration = Duration(minutes: 5);

  // NUEVO: Caché local de pedidos originales para filtrado instantáneo
  List<Pedido> _pedidosOriginales = [];

  // Filtros
  String _filtroEstado = 'todos';
  String _filtroTipoEntrega = 'todos';
  String _filtroFranjaHoraria = 'todos';
  String _busqueda = '';

  // MODIFICADO: Variables para infinite scroll
  int _currentOffset = 0; // Reemplaza _currentPage
  final int _itemsPerPage = 20;
  bool _hasMoreData = true; // NUEVO: Indica si hay más datos disponibles
  bool _allDataLoaded =
      false; // NUEVO: Indica si todos los datos han sido cargados

  // Getters
  List<Pedido> get pedidos => _pedidosFiltrados;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore; // NUEVO
  bool get hasMoreData => _hasMoreData; // NUEVO
  bool get allDataLoaded => _allDataLoaded; // NUEVO
  String? get error => _error;
  String get filtroEstado => _filtroEstado;
  String get filtroTipoEntrega => _filtroTipoEntrega;
  String get filtroFranjaHoraria => _filtroFranjaHoraria;
  String get busqueda => _busqueda;
  int get totalPedidos =>
      _pedidos.length; // MODIFICADO: Ahora retorna el total cargado

  // Estadísticas calculadas
  int get pedidosPreparando =>
      _pedidos.where((p) => p.estado == 'preparando').length;
  int get pedidosEnReparto =>
      _pedidos.where((p) => p.estado == 'en_reparto').length;
  int get pedidosListosRecogida =>
      _pedidos.where((p) => p.estado == 'listo_recogida').length;
  int get pedidosEntregados =>
      _pedidos.where((p) => p.estado == 'entregado').length;

  double get ventasTotal =>
      _pedidos.fold(0.0, (sum, pedido) => sum + pedido.resumen.total);

  // Inicializar provider
  Future<void> init() async {
    await _apiService.init();
    await cargarPedidos();
  }

  // Cargar categorías desde la API
  Future<void> _cargarCategorias() async {
    if (_categoriasLoaded && _categoriasCache.isNotEmpty) {
      return; // Ya están cargadas
    }

    try {
      print('📦 Cargando categorías desde API...');
      final response = await _apiService.getCategorias();

      if (response['success'] == true && response['data'] != null) {
        _categoriasCache.clear();

        for (var categoria in response['data']) {
          final idTambo = categoria['id_tambo'] as int;
          final nombre = categoria['nombre'] as String;
          _categoriasCache[idTambo] = nombre;
        }

        _categoriasLoaded = true;
        print('✅ Categorías cargadas: ${_categoriasCache.length} categorías');

        // Log de algunas categorías para debug
        var count = 0;
        _categoriasCache.forEach((idTambo, nombre) {
          if (count < 5) {
            print('   - ID $idTambo: $nombre');
            count++;
          }
        });
        if (_categoriasCache.length > 5) {
          print('   ... y ${_categoriasCache.length - 5} categorías más');
        }
      } else {
        print(
            '⚠️ Error al cargar categorías: ${response['error'] ?? 'Respuesta inválida'}');
      }
    } catch (e) {
      print('❌ Error al cargar categorías: $e');
      // No lanzar error, continuar sin categorías
    }
  }

  // NUEVO: Método para aplicar estados guardados localmente
  Future<void> _aplicarEstadosLocales() async {
    for (int i = 0; i < _pedidos.length; i++) {
      final pedido = _pedidos[i];
      final estadosGuardados =
          await _persistenceService.obtenerEstadosPreparacion(pedido.id);

      if (estadosGuardados.isNotEmpty) {
        final productosActualizados = <Producto>[];

        for (final producto in pedido.productos) {
          final estadoGuardado = estadosGuardados.firstWhere(
            (estado) => estado.productoId == producto.id,
            orElse: () => PreparacionEstado(
              id: 0,
              pedidoId: pedido.id,
              productoId: producto.id,
              estado: 'pendiente',
              timestamp: DateTime.now(),
              comentario: '',
              importeAfectado: 0.0,
            ),
          );

          // Crear producto con estado actualizado
          final productoActualizado = Producto(
            idTambo: producto.idTambo,
            textoWeb: producto.textoWeb ?? '',
            referencia: producto.referencia,
            accionCompra: producto.accionCompra,
            id: producto.id,
            idPedido: producto.idPedido,
            idProducto: producto.idProducto,
            detalles: producto.detalles,
            cantidad: producto.cantidad,
            precioUnidad: producto.precioUnidad,
            iva: producto.iva,
            subtotal: producto.subtotal,
            categoria: producto.categoria,
            codigoBarras: producto.codigoBarras,
            estadoPreparacion: estadoGuardado.estado, // Aplicar estado guardado
            fechaEscaneo: estadoGuardado.timestamp,
            observaciones: estadoGuardado.comentario,
          );
          productosActualizados.add(productoActualizado);
        }

        // Crear pedido actualizado con productos que tienen estados aplicados
        final pedidoActualizado = Pedido(
          id: pedido.id,
          cliente: pedido.cliente,
          estado: pedido.estado,
          tipoEntrega: pedido.tipoEntrega,
          total: pedido.total,
          metodoPago: pedido.metodoPago,
          productos: productosActualizados, // Productos con estados aplicados
          resumen: pedido.resumen,
          idEnvio: pedido.idEnvio,
          estadoDesc: pedido.estadoDesc,
          observaciones: pedido.observaciones,
          franja: pedido.franja,
          fechaPedido: pedido.fechaPedido,
          fechaEntregaEstimada: pedido.fechaEntregaEstimada,
          franjaHoraria: pedido.franjaHoraria,
          clienteObj: pedido.clienteObj,
          observacionesGenerales: pedido.observacionesGenerales,
          estadoPago: pedido.estadoPago,
          repartidor: pedido.repartidor,
          vehiculo: pedido.vehiculo,
          codigoRecogida: pedido.codigoRecogida,
          tiempoEstimadoLlegada: pedido.tiempoEstimadoLlegada,
        );

        _pedidos[i] = pedidoActualizado;
      }
    }
  }

  // ✅ REEMPLAZAR método buscarPedidos con versión optimizada
  Future<void> buscarPedidos(String query) async {
    _busqueda = query;

    // Cancelar timer anterior si existe
    _debounceTimer?.cancel();

    if (query.isEmpty) {
      await cargarPedidos(refresh: true);
      return;
    }

    // Para consultas cortas, usar filtrado local instantáneo
    if (query.length < _minSearchLength && _pedidosOriginales.isNotEmpty) {
      _filtrarLocalmente(query);
      return;
    }

    // Verificar caché para consultas largas
    if (_isCacheValid() && _searchCache.containsKey(query)) {
      _pedidos = List.from(_searchCache[query]!);
      _aplicarFiltros();
      notifyListeners();
      return;
    }

    // Aplicar debouncing para búsquedas en servidor
    _debounceTimer = Timer(_debounceDelay, () {
      _ejecutarBusquedaServidor(query);
    });
  }

  // NUEVO: Filtrado local instantáneo
  void _filtrarLocalmente(String query) {
    final queryLower = query.toLowerCase();
    final pedidosFiltrados = _pedidosOriginales.where((pedido) {
      return pedido.cliente.toLowerCase().contains(queryLower) ||
          pedido.id.toString().contains(query) ||
          (pedido.observaciones?.toLowerCase().contains(queryLower) ?? false) ||
          pedido.productos.any((producto) =>
              producto.detalles.toLowerCase().contains(queryLower));
    }).toList();

    _pedidos = pedidosFiltrados;
    _aplicarFiltros();
    notifyListeners();
  }

  // NUEVO: Ejecutar búsqueda en servidor con debouncing
  Future<void> _ejecutarBusquedaServidor(String query) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final pedidosData = await _apiService.searchPedidos(query);
      final resultados =
          pedidosData.map((data) => _mapApiToPedido(data)).toList();

      // Guardar en caché
      _searchCache[query] = List.from(resultados);
      _lastCacheUpdate = DateTime.now();

      _pedidos = resultados;
      _aplicarFiltros();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Error en la búsqueda: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // NUEVO: Verificar si el caché es válido
  bool _isCacheValid() {
    if (_lastCacheUpdate == null) return false;
    return DateTime.now().difference(_lastCacheUpdate!) < _cacheExpiration;
  }

  // NUEVO: Limpiar caché
  void _limpiarCache() {
    _searchCache.clear();
    _lastCacheUpdate = null;
  }

  // Cargar pedidos desde la API
  Future<void> cargarPedidos({bool refresh = false}) async {
    if (refresh) {
      _currentOffset = 0;
      _pedidos.clear();
      _pedidosOriginales.clear();
      _hasMoreData = true;
      _allDataLoaded = false;
      _limpiarCache();
    }

    // Evitar múltiples cargas simultáneas
    if (_isLoading && !refresh) return;

    _isLoading = refresh;
    _isLoadingMore = !refresh;
    _error = null;
    notifyListeners();

    try {
      // Cargar categorías primero
      await _cargarCategorias();

      final response = await _apiService.getPedidos(
        page: (_currentOffset ~/ _itemsPerPage) + 1,
        limit: _itemsPerPage,
        estado: _filtroEstado != 'todos' ? _filtroEstado : null,
      );

      final List<dynamic> pedidosData = response['pedidos'] ?? [];
      final pagination = response['pagination'] ?? {};

      // Convertir datos de API a modelos Pedido
      print('📊 Tipo de pedidosData: ${pedidosData.runtimeType}');
      if (pedidosData.isNotEmpty) {
        print('📊 Tipo del primer elemento: ${pedidosData.first.runtimeType}');
        print('📊 Contenido del primer elemento: ${pedidosData.first}');
      }

      final nuevosPedidos = pedidosData
          .where((data) {
            if (data is! Map<String, dynamic>) {
              print('⚠️ Elemento ignorado (no es Map): $data');
              return false;
            }
            return true;
          })
          .map((data) => _mapApiToPedido(data as Map<String, dynamic>))
          .toList();

      if (refresh) {
        _pedidos = nuevosPedidos;
        _pedidosOriginales = List.from(nuevosPedidos);
      } else {
        // CORREGIDO: Filtrar pedidos duplicados antes de agregar
        final pedidosExistentesIds = _pedidos.map((p) => p.id).toSet();
        final pedidosNuevosUnicos = nuevosPedidos
            .where((pedido) => !pedidosExistentesIds.contains(pedido.id))
            .toList();

        _pedidos.addAll(pedidosNuevosUnicos);
        _pedidosOriginales.addAll(pedidosNuevosUnicos);

        // Actualizar offset solo con pedidos realmente nuevos
        _currentOffset += pedidosNuevosUnicos.length;
      }

      // Actualizar offset y estado de carga
      _currentOffset += nuevosPedidos.length;

      // Verificar si hay más datos disponibles
      final totalDisponible = pagination['total'] ?? 0;
      _hasMoreData = _currentOffset < totalDisponible;
      _allDataLoaded = !_hasMoreData;

      // Si no se cargaron nuevos pedidos, marcar como sin más datos
      if (nuevosPedidos.isEmpty) {
        _hasMoreData = false;
        _allDataLoaded = true;
      }

      // NUEVO: Aplicar estados guardados localmente
      await _aplicarEstadosLocales();

      _aplicarFiltros();
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    } catch (e) {
      _error = 'Error al cargar los pedidos: $e';
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // NUEVO: Método específico para cargar más pedidos (infinite scroll)
  Future<void> cargarMasPedidos() async {
    if (!_hasMoreData || _isLoading || _isLoadingMore || _allDataLoaded) {
      return;
    }

    await cargarPedidos(refresh: false);
  }

  // NUEVO: Método para verificar si se debe cargar más contenido
  bool shouldLoadMore(double scrollPosition, double maxScrollExtent) {
    const double threshold = 200.0; // Cargar cuando falten 200px para el final
    return scrollPosition >= (maxScrollExtent - threshold) &&
        _hasMoreData &&
        !_isLoading &&
        !_isLoadingMore;
  }

  // MODIFICADO: Reset para búsquedas
  void _resetInfiniteScroll() {
    _currentOffset = 0;
    _hasMoreData = true;
    _allDataLoaded = false;
  }

  // Buscar productos públicamente (para validación en tiempo real)
  Future<List<Map<String, dynamic>>> buscarProductos(String query) async {
    try {
      final productos = await _apiService.searchProductos(query);
      return List<Map<String, dynamic>>.from(productos);
    } catch (e) {
      print('❌ Error al buscar productos: $e');
      return [];
    }
  }

  // Obtener pedido por ID
  Future<Pedido?> obtenerPedidoPorId(int id) async {
    try {
      print('🔍 Obteniendo pedido con ID: $id');
      final response = await _apiService.getPedidoById(id);
      print('📦 Datos recibidos de la API: $response');
      print('📦 Tipo de respuesta: ${response.runtimeType}');
      print('📦 Claves de la respuesta: ${response.keys.toList()}');

      // LOG ESPECÍFICO PARA PEDIDO 713
      if (id == 713) {
        print('🚨 [PEDIDO 713] Análisis detallado:');
        print('🚨 [PEDIDO 713] Respuesta completa: ${response.toString()}');
        if (response.containsKey('productos')) {
          print(
              '🚨 [PEDIDO 713] Campo productos existe: ${response['productos']}');
          print(
              '🚨 [PEDIDO 713] Tipo de productos: ${response['productos'].runtimeType}');
          if (response['productos'] is List) {
            print(
                '🚨 [PEDIDO 713] Cantidad de productos en lista: ${(response['productos'] as List).length}');
          }
        }
        if (response.containsKey('resumen')) {
          print('🚨 [PEDIDO 713] Resumen: ${response['resumen']}');
          if (response['resumen'] != null &&
              response['resumen']['total_productos'] != null) {
            print(
                '🚨 [PEDIDO 713] Total productos en resumen: ${response['resumen']['total_productos']}');
          }
        }
      }

      if (response.isEmpty) {
        print('❌ No se recibieron datos de la API');
        return null;
      }

      // La API puede devolver el pedido en diferentes formatos
      Map<String, dynamic> pedidoData;

      if (response.containsKey('data') && response['data'] is List) {
        // Formato con array en 'data'
        print('📋 Formato detectado: Array en data');
        final data = response['data'] as List;
        if (data.isEmpty) {
          print('❌ No se encontró el pedido con ID: $id');
          return null;
        }
        pedidoData = data[0];
      } else if (response.containsKey('data') && response['data'] is Map) {
        // Formato con objeto en 'data'
        print('📋 Formato detectado: Objeto en data');
        pedidoData = response['data'] as Map<String, dynamic>;
      } else if (response.containsKey('id_pedido')) {
        // Formato directo del pedido
        print('📋 Formato detectado: Pedido directo');
        pedidoData = response;
      } else if (response.containsKey('id')) {
        // Formato con 'id' en lugar de 'id_pedido'
        print('📋 Formato detectado: Pedido con id');
        pedidoData = Map<String, dynamic>.from(response);
        // Convertir 'id' a 'id_pedido' si es necesario
        if (!pedidoData.containsKey('id_pedido') &&
            pedidoData.containsKey('id')) {
          pedidoData['id_pedido'] = pedidoData['id'];
        }
      } else if (response.containsKey('id_envio')) {
        // Formato de información de envío - preservar productos y resumen originales
        print('📋 Formato detectado: Información de envío');
        pedidoData = {
          'id_pedido': id,
          'id_envio': response['id_envio'],
          'cliente': response['cliente'] ?? 'Cliente no especificado',
          'fecha_pedido': response['fecha_pedido'],
          'franja': response['franja'],
          'observaciones': response['observaciones'],
          'estado': 'pendiente',
          'tipo_entrega': 'domicilio',
          // Preservar productos originales si existen
          'productos': response['productos'] ?? [],
          // Preservar resumen original si existe
          'resumen': response['resumen'] ??
              {
                'subtotal': 0.0,
                'total_productos': 0,
                'total_items': 0,
                'descuentos': 0.0,
                'impuestos': 0.0,
                'gastos_envio': 0.0,
                'total': 0.0
              }
        };

        print(
            '📦 Productos preservados: ${(response['productos'] as List?)?.length ?? 0}');
        print(
            '📦 Resumen preservado: ${response['resumen'] != null ? 'Sí' : 'No'}');
      } else {
        print('❌ Formato de respuesta no reconocido para pedido ID: $id');
        print('📦 Estructura de respuesta: ${response.toString()}');
        return null;
      }

      // Validar que el pedido tenga productos
      if (pedidoData['productos'] == null ||
          (pedidoData['productos'] is List &&
              (pedidoData['productos'] as List).isEmpty)) {
        print(
            '⚠️ ADVERTENCIA: Pedido $id no tiene productos en la respuesta de la API');
        print('📋 Estructura completa: ${pedidoData.toString()}');
      }

      print('📋 Datos del pedido a mapear: $pedidoData');
      final pedido = _mapApiToPedido(pedidoData);
      print('✅ Pedido mapeado exitosamente: ${pedido.id} - ${pedido.cliente}');
      // NUEVO: Integrar/actualizar el pedido en la lista interna para
      // que el estado se sincronice con la UI y se oculte el botón "Completar"
      final idx = _pedidos.indexWhere((p) => p.id == pedido.id);
      if (idx == -1) {
        _pedidos.add(pedido);
      } else {
        _pedidos[idx] = pedido;
      }
      _aplicarFiltros();
      notifyListeners();
      return pedido;
    } catch (e) {
      print('❌ Error al obtener pedido: $e');
      _error = 'Error al obtener pedido: $e';
      notifyListeners();
      return null;
    }
  }

  // Actualizar estado del pedido
  Future<bool> actualizarEstadoPedido(int id, String nuevoEstado) async {
    try {
      await _apiService.updatePedidoStatus(id, nuevoEstado);

      // Actualizar el pedido en la lista local
      final index = _pedidos.indexWhere((p) => p.id == id);
      if (index != -1) {
        // Crear una copia del pedido con el nuevo estado
        final pedidoActualizado = Pedido(
          id: _pedidos[index].id,
          cliente: _pedidos[index].cliente,
          estado: nuevoEstado,
          tipoEntrega: _pedidos[index].tipoEntrega,
          total: _pedidos[index].total,
          metodoPago: _pedidos[index].metodoPago,
          productos: _pedidos[index].productos,
          resumen: _pedidos[index].resumen,
          // Campos opcionales
          idEnvio: _pedidos[index].idEnvio,
          estadoDesc: _pedidos[index].estadoDesc,
          observaciones: _pedidos[index].observaciones,
          franja: _pedidos[index].franja,
          fechaPedido: _pedidos[index].fechaPedido,
          fechaEntregaEstimada: _pedidos[index].fechaEntregaEstimada,
          franjaHoraria: _pedidos[index].franjaHoraria,
          clienteObj: _pedidos[index].clienteObj,
          observacionesGenerales: _pedidos[index].observacionesGenerales,
          estadoPago: _pedidos[index].estadoPago,
          repartidor: _pedidos[index].repartidor,
          vehiculo: _pedidos[index].vehiculo,
          codigoRecogida: _pedidos[index].codigoRecogida,
          tiempoEstimadoLlegada: _pedidos[index].tiempoEstimadoLlegada,
        );

        _pedidos[index] = pedidoActualizado;
        _aplicarFiltros();
        notifyListeners();
      }

      return true;
    } catch (e) {
      _error = 'Error al actualizar estado: $e';
      notifyListeners();
      return false;
    }
  }

  // Actualizar estado de producto con soporte para sustituciones
  Future<bool> actualizarEstadoProducto(
    int pedidoId,
    String productoId,
    String nuevoEstado, {
    String? codigoBarras,
    DateTime? fechaEscaneo,
    String? productoSustitutoNombre,
    String? productoSustitutoSku,
    String? observaciones,
    double? cantidadNoDisponible,
    double? cantidadSustitucion, // Nuevo parámetro
  }) async {
    try {
      // Buscar el pedido y producto primero
      final index = _pedidos.indexWhere((p) => p.id == pedidoId);
      if (index == -1) {
        throw Exception('Pedido no encontrado');
      }

      final pedido = _pedidos[index];
      final productoIndex =
          pedido.productos.indexWhere((p) => p.id.toString() == productoId);
      if (productoIndex == -1) {
        throw Exception('Producto no encontrado');
      }

      final producto = pedido.productos[productoIndex];

      // Si es una sustitución, crear el registro en la API
      if (nuevoEstado == 'sustituido' &&
          productoSustitutoNombre != null &&
          productoSustitutoNombre.isNotEmpty) {
        // Buscar el producto sustituto
        final productosEncontrados = await _apiService.searchProductos(
          productoSustitutoSku ?? productoSustitutoNombre,
        );

        if (productosEncontrados.isNotEmpty) {
          final productoSustituto = productosEncontrados.first;

          // Crear la sustitución
          final sustitucionResponse = await _apiService.createSustitucion(
            idSustituido: int.tryParse(producto.idProducto.toString()) ?? 0,
            idSustituto: int.tryParse(
                    productoSustituto['id_producto']?.toString() ?? '0') ??
                0,
            idEnvio: pedido.idEnvio ?? 0,
            cantidad: cantidadSustitucion ?? producto.cantidad,
            precio: double.tryParse(
                    productoSustituto['precio']?.toString() ?? '0') ??
                0.0,
            iva: double.tryParse(productoSustituto['iva']?.toString() ?? '0') ??
                0.0,
          );

          if (sustitucionResponse['success'] == true) {
            print(
                '✅ Sustitución creada exitosamente: ${sustitucionResponse['id']}');
            print(
                '   Producto sustituido: ${sustitucionResponse['producto_sustituido']}');
            print(
                '   Producto sustituto: ${sustitucionResponse['producto_sustituto']}');
            print('   Cantidad: ${cantidadSustitucion ?? producto.cantidad}');
          }
        }
      }

      // Actualizar localmente (mantener la lógica existente)
      final productos = List<Producto>.from(pedido.productos);

      // Crear producto actualizado
      final productoActualizado = Producto(
        id: producto.id,
        idPedido: producto.idPedido,
        idProducto: producto.idProducto,
        detalles: producto.detalles,
        cantidad: cantidadSustitucion ??
            producto.cantidad, // Usar nueva cantidad si se especifica
        precioUnidad: producto.precioUnidad,
        iva: producto.iva,
        subtotal: producto.subtotal,
        accionCompra: producto.accionCompra,
        servido: producto.servido,
        referencia: producto.referencia,
        textoWeb: producto.textoWeb,
        idTambo: producto.idTambo,
        // Campos opcionales
        nombre: producto.nombre,
        sku: producto.sku,
        categoria: producto.categoria,
        subcategoria: producto.subcategoria,
        marca: producto.marca,
        unidadMedida: producto.unidadMedida,
        precioUnitario: producto.precioUnitario,
        estadoPreparacion: nuevoEstado,
        codigoBarras: codigoBarras ?? producto.codigoBarras,
        observaciones: observaciones ?? producto.observaciones,
        fechaEscaneo: fechaEscaneo ?? producto.fechaEscaneo,
        productoSustitutoNombre: productoSustitutoNombre,
        productoSustitutoSku: productoSustitutoSku,
      );

      productos[productoIndex] = productoActualizado;

      // NUEVO: calcular si el pedido queda parcialmente preparado
      final totalProductos = productos.length;
      final procesados = productos.where((p) {
        final estado = (p.estadoPreparacion ?? '').toLowerCase();
        return estado == 'despachado' ||
            estado == 'no_disponible' ||
            estado == 'sustituido';
      }).length;
      final esParcialmentePreparado =
          procesados > 0 && procesados < totalProductos;

      // Determinar el nuevo estado del pedido localmente
      String estadoNuevoPedido = pedido.estado;
      final esPendiente =
          estadoNuevoPedido == '1' || estadoNuevoPedido.toLowerCase() == 'pendiente';
      if (esParcialmentePreparado && esPendiente) {
        estadoNuevoPedido = 'preparando';
      }

      // Crear pedido actualizado con posible cambio de estado a 'preparando'
      final pedidoActualizado = Pedido(
        id: pedido.id,
        cliente: pedido.cliente,
        estado: estadoNuevoPedido,
        tipoEntrega: pedido.tipoEntrega,
        total: pedido.total,
        metodoPago: pedido.metodoPago,
        productos: productos,
        resumen: pedido.resumen,
        // Campos opcionales
        idEnvio: pedido.idEnvio,
        estadoDesc: pedido.estadoDesc,
        observaciones: pedido.observaciones,
        franja: pedido.franja,
        fechaPedido: pedido.fechaPedido,
        fechaEntregaEstimada: pedido.fechaEntregaEstimada,
        franjaHoraria: pedido.franjaHoraria,
        clienteObj: pedido.clienteObj,
        observacionesGenerales: pedido.observacionesGenerales,
        estadoPago: pedido.estadoPago,
        repartidor: pedido.repartidor,
        vehiculo: pedido.vehiculo,
        codigoRecogida: pedido.codigoRecogida,
        tiempoEstimadoLlegada: pedido.tiempoEstimadoLlegada,
      );

      _pedidos[index] = pedidoActualizado;
      _aplicarFiltros();
      notifyListeners();

      // NUEVO: Sincronizar con API si cambiamos a 'preparando'
      if (estadoNuevoPedido == 'preparando' && pedido.estado != 'preparando') {
        try {
          await actualizarEstadoPedido(pedidoId, 'preparando');
        } catch (_) {
          // Mantener estado local 'preparando' aunque falle la API
        }
      }

      return true;
    } catch (e) {
      _error = 'Error al actualizar producto: $e';
      notifyListeners();
      return false;
    }
  }

  // Buscar producto sustituto por SKU o nombre
  Future<Map<String, dynamic>?> _buscarProductoSustituto(String query) async {
    try {
      final productos = await _apiService.searchProductos(query);
      if (productos.isNotEmpty) {
        return productos.first;
      }
      return null;
    } catch (e) {
      print('❌ Error al buscar producto sustituto: $e');
      return null;
    }
  }

  // Obtener sustituciones de un envío
  Future<List<Map<String, dynamic>>> obtenerSustituciones(int idEnvio) async {
    try {
      final response = await _apiService.getSustitucionesByEnvio(idEnvio);
      return List<Map<String, dynamic>>.from(response['sustituciones'] ?? []);
    } catch (e) {
      print('❌ Error al obtener sustituciones: $e');
      return [];
    }
  }

  // Aplicar filtros
  void aplicarFiltroEstado(String estado) {
    _filtroEstado = estado;
    _aplicarFiltros();
    notifyListeners();
  }

  void aplicarFiltroTipoEntrega(String tipo) {
    _filtroTipoEntrega = tipo;
    _aplicarFiltros();
    notifyListeners();
  }

  void aplicarFiltroFranjaHoraria(String franja) {
    _filtroFranjaHoraria = franja;
    _aplicarFiltros();
    notifyListeners();
  }

  void _aplicarFiltros() {
    _pedidosFiltrados = _pedidos.where((pedido) {
      bool cumpleFiltroEstado =
          _filtroEstado == 'todos' || pedido.estado == _filtroEstado;
      bool cumpleFiltroTipo = _filtroTipoEntrega == 'todos' ||
          pedido.tipoEntrega == _filtroTipoEntrega;
      bool cumpleFiltroFranja = _filtroFranjaHoraria == 'todos' ||
          _verificarFranjaHoraria(pedido, _filtroFranjaHoraria);
      bool cumpleBusqueda = _busqueda.isEmpty ||
          pedido.id
              .toString()
              .toLowerCase()
              .contains(_busqueda.toLowerCase()) ||
          pedido.cliente.toLowerCase().contains(_busqueda.toLowerCase()) ||
          (pedido.clienteObj?.nombre
                  .toLowerCase()
                  .contains(_busqueda.toLowerCase()) ??
              false) ||
          (pedido.clienteObj?.email
                  .toLowerCase()
                  .contains(_busqueda.toLowerCase()) ??
              false);

      return cumpleFiltroEstado &&
          cumpleFiltroTipo &&
          cumpleFiltroFranja &&
          cumpleBusqueda;
    }).toList();
  }

  bool _verificarFranjaHoraria(Pedido pedido, String franja) {
    if (pedido.fechaEntregaEstimada == null) return false;

    final hora = pedido.fechaEntregaEstimada!.hour;

    switch (franja) {
      case 'manana':
        return hora >= 8 && hora < 12;
      case 'mediodia':
        return hora >= 12 && hora < 16;
      case 'tarde':
        return hora >= 16 && hora < 20;
      case 'noche':
        return hora >= 20 || hora < 8;
      default:
        return true;
    }
  }

  // Mapear estado descriptivo a ID numérico
  String _mapearEstadoDescriptivoAId(String estado) {
    final valor = estado.toString(); // Asegura String aunque venga numérico
    switch (valor.toLowerCase()) {
      case 'en espera de preparación':
      case 'en espera de preparacion':
      case 'pendiente':
        return '1';
      case 'servido':
      case 'listo_recogida':
      case 'preparado':
        return '2';
      case 'pendiente de pago':
        return '3';
      default:
        // Si ya viene como ID numérico ('1','2','7', etc.), devolver tal cual
        if (RegExp(r'^\d+$').hasMatch(valor)) return valor;
        return valor;
    }
  }

  // Mapear datos de API a modelo Pedido
  Pedido _mapApiToPedido(Map<String, dynamic> pedidoData) {
    // Debug específico para el pedido 543
    final pedidoId = int.tryParse(pedidoData['id_pedido']?.toString() ?? '0') ?? 0;
    if (pedidoId == 543) {
      print('🔍 [DEBUG PEDIDO 543] Datos completos del backend:');
      print('   Estado recibido: "${pedidoData['estado']}"');
      print('   Estado desc: "${pedidoData['estado_desc']}"');
      print('   Datos completos: $pedidoData');
    }
    
    final productosData = pedidoData['productos'];
    final List<Producto> productosMapeados = [];
    final Map<String, List<Producto>> productosAgrupados = {
      'CARNICERÍA': [],
      'CHARCUTERÍA AL CORTE': [],
      'FRUTERÍA': [],
      'OTROS': [],
    };

    if (productosData is Map<String, dynamic>) {
      productosData.forEach((categoria, productosLista) {
        if (productosLista is List) {
          for (var prodData in productosLista) {
            final producto = Producto(
              id: int.tryParse(prodData['id']?.toString() ?? '0') ?? 0,
              idPedido:
                  int.tryParse(pedidoData['id_pedido']?.toString() ?? '0') ?? 0,
              idProducto:
                  int.tryParse(prodData['id_producto']?.toString() ?? '0') ?? 0,
              detalles: prodData['detalles'] ??
                  prodData['nombre'] ??
                  'Producto sin nombre',
              cantidad:
                  double.tryParse(prodData['cantidad']?.toString() ?? '0.0') ??
                      0.0,
              precioUnidad: double.tryParse(
                      prodData['precio_unidad']?.toString() ?? '0.0') ??
                  0.0,
              iva: double.tryParse(prodData['iva']?.toString() ?? '0.0') ?? 0.0,
              subtotal:
                  double.tryParse(prodData['subtotal']?.toString() ?? '0.0') ??
                      0.0,
              accionCompra:
                  int.tryParse(prodData['accion_compra']?.toString() ?? '0') ??
                      0,
              referencia: prodData['referencia'] ?? '',
              textoWeb: prodData['texto_web'] ?? '',
              idTambo:
                  int.tryParse(prodData['categoria_id']?.toString() ?? '0') ??
                      0,
              ean: (prodData['eans_array'] as List<dynamic>?)
                      ?.cast<String>()
                      ?.join(', ') ??
                  prodData['eans'] ??
                  '',
              categoria: categoria,
              categoriaTamboId:
                  int.tryParse(prodData['categoria_id']?.toString() ?? '0'),
              categoriaNombre: prodData['categoria_nombre'] ?? '',
              nombre: prodData['detalles'] ??
                  prodData['nombre'] ??
                  'Producto sin nombre',
              codigoBarras: prodData['ean']?.toString() ?? '',
              unidadMedida: 'unidad',
              estadoPreparacion: 'pendiente',
            );
            productosMapeados.add(producto);

            if (productosAgrupados.containsKey(categoria)) {
              productosAgrupados[categoria]!.add(producto);
            } else {
              productosAgrupados['OTROS']!.add(producto);
            }
          }
        }
      });
    }

    final resumen = ResumenPedido(
      subtotal: double.tryParse(
              pedidoData['resumen']?['subtotal']?.toString() ?? '0') ??
          0.0,
      totalProductos: int.tryParse(
              pedidoData['resumen']?['total_productos']?.toString() ?? '0') ??
          0,
      totalItems: int.tryParse(
              pedidoData['resumen']?['total_items']?.toString() ?? '0') ??
          0,
      descuentos: double.tryParse(
              pedidoData['resumen']?['descuentos']?.toString() ?? '0') ??
          0.0,
      impuestos: double.tryParse(
              pedidoData['resumen']?['impuestos']?.toString() ?? '0') ??
          0.0,
      gastosEnvio: double.tryParse(
              pedidoData['resumen']?['gastos_envio']?.toString() ?? '0') ??
          0.0,
      total:
          double.tryParse(pedidoData['resumen']?['total']?.toString() ?? '0') ??
              0.0,
      subtotalProductos: double.tryParse(
              pedidoData['resumen']?['subtotal']?.toString() ?? '0') ??
          0.0,
      iva: double.tryParse(
              pedidoData['resumen']?['impuestos']?.toString() ?? '0') ??
          0.0,
      gastoEnvio: double.tryParse(
              pedidoData['resumen']?['gastos_envio']?.toString() ?? '0') ??
          0.0,
      moneda: 'EUR',
    );

    return Pedido(
      id: pedidoId,
      cliente: pedidoData['nombre_cliente'] ?? 'Cliente no especificado',
      estado: _mapearEstadoDescriptivoAId(pedidoData['estado'] ?? 'desconocido'),
      tipoEntrega: pedidoData['tipo_entrega'] ?? 'domicilio',
      total: double.tryParse(pedidoData['total']?.toString() ?? '0.0') ?? 0.0,
      metodoPago: pedidoData['metodo_pago'] ?? 'No especificado',
      productos: productosMapeados,
      productosAgrupados: productosAgrupados,
      resumen: resumen,
      idEnvio: int.tryParse(pedidoData['id_envio']?.toString() ?? '0'),
      estadoDesc: pedidoData['estado_desc'] ?? '',
      observaciones: pedidoData['observaciones'] ?? '',
      franja: pedidoData['franja'] ?? '',
      fechaPedido: pedidoData['fecha_pedido'] != null
          ? DateTime.tryParse(pedidoData['fecha_pedido'])
          : null,
      fechaEntregaEstimada: pedidoData['fecha_entrega_estimada'] != null
          ? DateTime.tryParse(pedidoData['fecha_entrega_estimada'])
          : null,
      franjaHoraria: pedidoData['franja_horaria'] ?? '',
      clienteObj: pedidoData['cliente'] != null &&
              pedidoData['cliente'] is Map<String, dynamic>
          ? Cliente.fromJson(pedidoData['cliente'] as Map<String, dynamic>)
          : Cliente(
              id: '0',
              nombre: pedidoData['cliente']?.toString() ??
                  pedidoData['nombre_cliente'] ??
                  'Cliente no especificado',
              email: '',
              telefono: '',
            ),
      observacionesGenerales: pedidoData['observaciones_generales'] ?? '',
      estadoPago: pedidoData['estado_pago'] ?? '',
      repartidor: pedidoData['repartidor'] ?? '',
      vehiculo: pedidoData['vehiculo'] ?? '',
      codigoRecogida: pedidoData['codigo_recogida'] ?? '',
      tiempoEstimadoLlegada: pedidoData['tiempo_estimado_llegada'],
    );
  }

  // Limpiar filtros
  void limpiarFiltros() {
    _filtroEstado = 'todos';
    _filtroTipoEntrega = 'todos';
    _filtroFranjaHoraria = 'todos';
    _busqueda = '';
    _aplicarFiltros();
    notifyListeners();
  }

  // Obtener pedidos por estado específico
  List<Pedido> obtenerPedidosPorEstado(String estado) {
    return _pedidosFiltrados
        .where((pedido) => pedido.estado == estado)
        .toList();
  }

  // Obtener pedidos urgentes (próximos a vencer o con retraso)
  List<Pedido> get pedidosUrgentes {
    final ahora = DateTime.now();
    return _pedidosFiltrados.where((pedido) {
      // Considerar urgente si la entrega es en las próximas 2 horas
      if (pedido.fechaEntregaEstimada == null) return false;
      final tiempoRestante = pedido.fechaEntregaEstimada!.difference(ahora);
      return tiempoRestante.inHours <= 2 && tiempoRestante.inMinutes > 0;
    }).toList();
  }

  // Calcular si un pedido está parcialmente preparado
  Future<Map<String, dynamic>> calcularProgresoPreparacion(int pedidoId) async {
    try {
      final estados =
          await _persistenceService.obtenerEstadosPreparacion(pedidoId);
      final pedido = _pedidos.firstWhere((p) => p.id == pedidoId);

      final totalProductos = pedido.productos.length;
      final productosPreparados = estados.length;
      final productosServidos = estados.where((e) => e.esDespachado).length;
      final productosNoDisponibles =
          estados.where((e) => e.esNoDisponible).length;
      final productosSustituidos = estados.where((e) => e.esSustituido).length;

      final progreso =
          totalProductos > 0 ? productosPreparados / totalProductos : 0.0;
      final estaCompleto = productosPreparados == totalProductos;
      final estaParcialmentePreparado =
          productosPreparados > 0 && !estaCompleto;

      return {
        'totalProductos': totalProductos,
        'productosPreparados': productosPreparados,
        'productosServidos': productosServidos,
        'productosNoDisponibles': productosNoDisponibles,
        'productosSustituidos': productosSustituidos,
        'progreso': progreso,
        'estaCompleto': estaCompleto,
        'estaParcialmentePreparado': estaParcialmentePreparado,
      };
    } catch (e) {
      return {
        'totalProductos': 0,
        'productosPreparados': 0,
        'productosServidos': 0,
        'productosNoDisponibles': 0,
        'productosSustituidos': 0,
        'progreso': 0.0,
        'estaCompleto': false,
        'estaParcialmentePreparado': false,
      };
    }
  }

  // Verificar si un pedido está parcialmente preparado (método rápido)
  Future<bool> estaPedidoParcialmentePreparado(int pedidoId) async {
    final progreso = await calcularProgresoPreparacion(pedidoId);
    return progreso['estaParcialmentePreparado'] as bool;
  }

  // Refrescar datos
  Future<void> refresh() async {
    await cargarPedidos(refresh: true);
  }

  // NUEVO: Limpiar recursos
  @override
  void dispose() {
    _debounceTimer?.cancel();
    _limpiarCache();
    super.dispose();
  }
}
