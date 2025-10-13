import 'package:flutter/foundation.dart';
import 'package:tambo_admin/models/devoluion.dart';

import 'dart:async'; // NUEVO: Para Timer
import 'dart:convert';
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

  // NUEVO: Variables para devoluciones
  List<Devolucion> _devoluciones = [];
  bool _isLoadingDevoluciones = false;
  String? _errorDevoluciones;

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
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMoreData => _hasMoreData;
  bool get allDataLoaded => _allDataLoaded;
  String? get error => _error;
  String get filtroEstado => _filtroEstado;
  String get filtroTipoEntrega => _filtroTipoEntrega;
  String get filtroFranjaHoraria => _filtroFranjaHoraria;
  String get busqueda => _busqueda;
  int get totalPedidos => _pedidosOriginales.length;

  // NUEVO: base estable independientemente de búsqueda/filtros
  List<Pedido> get pedidosBase =>
      _pedidosOriginales.isNotEmpty ? _pedidosOriginales : _pedidos;

  // NUEVO: lista estable de pedidos activos para reparto (2/8, excluye entregados)
  List<Pedido> get pedidosActivosReparto {
    return pedidosBase.where((pedido) {
      final estado = pedido.estado.toLowerCase();
      final esListo = pedido.estado == '2' || estado == 'listo_recogida';
      final esEnReparto = pedido.estado == '8' || estado == 'en_reparto';
      final esEntregado = pedido.estado == '9' || estado == 'entregado';
      return (esListo || esEnReparto) && !esEntregado;
    }).toList();
  }

  // NUEVO: base estable independientemente de búsqueda/filtros
  // Getter ya definido más arriba; se elimina duplicado
  //   pedidosBase;

  // NUEVO: lista estable de pedidos activos para reparto (2/8, excluye entregados)
  /* List<Pedido> get pedidosActivosReparto {
    return pedidosBase.where((pedido) {
      final estado = pedido.estado.toLowerCase();
      final esListo = pedido.estado == '2' || estado == 'listo_recogida';
      final esEnReparto = pedido.estado == '8' || estado == 'en_reparto';
      final esEntregado = pedido.estado == '9' || estado == 'entregado';
      return (esListo || esEnReparto) && !esEntregado;
    }).toList();
  }*/

  // Getters de devoluciones
  List<Devolucion> get devoluciones => _devoluciones;
  bool get isLoadingDevoluciones => _isLoadingDevoluciones;
  String? get errorDevoluciones => _errorDevoluciones;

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
      // print('📦 Cargando categorías desde API...');
      final response = await _apiService.getCategorias();

      if (response['success'] == true && response['data'] != null) {
        _categoriasCache.clear();

        for (var categoria in response['data']) {
          final idTambo = categoria['id_tambo'] as int;
          final nombre = categoria['nombre'] as String;
          _categoriasCache[idTambo] = nombre;
        }

        _categoriasLoaded = true;
        //   print('✅ Categorías cargadas: ${_categoriasCache.length} categorías');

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

          // Solo aplicar estado guardado si el producto no tiene un estado específico del backend
          final estadoFinal = (producto.estadoPreparacion != null &&
                  producto.estadoPreparacion != 'pendiente')
              ? producto.estadoPreparacion!
              : estadoGuardado.estado;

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
            estadoPreparacion: estadoFinal, // Usar estado final calculado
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
    _debounceTimer?.cancel();

    if (query.isEmpty) {
      _busqueda = '';
      _pedidosFiltrados = List.from(_pedidosOriginales);
      _aplicarFiltros();
      notifyListeners();
      return;
    }

    if (query.length < _minSearchLength && _pedidosOriginales.isNotEmpty) {
      _filtrarLocalmente(query);
      return;
    }

    if (_isCacheValid() && _searchCache.containsKey(query)) {
      _pedidosFiltrados = List.from(_searchCache[query]!);
      notifyListeners();
      return;
    }

    _debounceTimer = Timer(_debounceDelay, () {
      _ejecutarBusquedaServidor(query);
    });
  }

  // NUEVO: Filtrado local instantáneo
  void _filtrarLocalmente(String query) {
    final queryLower = query.toLowerCase();
    final pedidosFiltrados = _pedidosOriginales.where((pedido) {
      final coincideBusqueda = pedido.cliente
              .toLowerCase()
              .contains(queryLower) ||
          pedido.id.toString().contains(query) ||
          (pedido.observaciones?.toLowerCase().contains(queryLower) ?? false) ||
          pedido.productos.any(
            (producto) => producto.detalles.toLowerCase().contains(queryLower),
          );

      final cumpleFiltroEstado =
          _filtroEstado == 'todos' || pedido.estado == _filtroEstado;
      final cumpleFiltroTipo = _filtroTipoEntrega == 'todos' ||
          pedido.tipoEntrega == _filtroTipoEntrega;
      final cumpleFiltroFranja = _filtroFranjaHoraria == 'todos' ||
          _verificarFranjaHoraria(pedido, _filtroFranjaHoraria);

      return coincideBusqueda &&
          cumpleFiltroEstado &&
          cumpleFiltroTipo &&
          cumpleFiltroFranja;
    }).toList();

    // No mutar la base; actualizar solo la lista filtrada
    _pedidosFiltrados = pedidosFiltrados;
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

      _searchCache[query] = List.from(resultados);
      _lastCacheUpdate = DateTime.now();

      // No mutar _pedidos; aplicar resultados directamente a la vista filtrada
      _pedidosFiltrados = resultados;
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

    _isLoading = true; // CORREGIDO: Siempre activar loading al inicio
    _isLoadingMore = !refresh;
    _error = null;
    notifyListeners();

    try {
      // NUEVO: Añadir delay mínimo para que se vea el loading
      await Future.delayed(const Duration(milliseconds: 500));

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
      //print('📊 Tipo de pedidosData: ${pedidosData.runtimeType}');
      if (pedidosData.isNotEmpty) {
        //  print('📊 Tipo del primer elemento: ${pedidosData.first.runtimeType}');
        //  print('📊 Contenido del primer elemento: ${pedidosData.first}');
      }

      final nuevosPedidos = <Pedido>[];

      for (var data in pedidosData) {
        if (data is! Map<String, dynamic>) {
          print('⚠️ Elemento ignorado (no es Map): $data');
          continue;
        }

        try {
          final pedido = _mapApiToPedido(data);
          nuevosPedidos.add(pedido);
        } catch (e) {
          print('❌ Error al mapear pedido: $e');
          print('📦 Datos del pedido problemático: $data');
          // Continuar con el siguiente pedido en lugar de fallar completamente
          continue;
        }
      }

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
  Future<Pedido?> obtenerPedidoPorId(int id,
      {bool actualizarLocal = true}) async {
    try {
      final response = await _apiService.getPedidoById(id);

      if (response.isEmpty) {
        print('❌ No se recibieron datos de la API');
        return null;
      }

      // La API puede devolver el pedido en diferentes formatos
      Map<String, dynamic> pedidoData;

      if (response.containsKey('data') && response['data'] is List) {
        // Formato con array en 'data'
        final data = response['data'] as List;
        if (data.isEmpty) {
          print('❌ No se encontró el pedido con ID: $id');
          return null;
        }
        pedidoData = data[0];
      } else if (response.containsKey('data') && response['data'] is Map) {
        // Formato con objeto en 'data'
        pedidoData = response['data'] as Map<String, dynamic>;
      } else if (response.containsKey('pedido') && response['pedido'] is Map) {
        // Formato con objeto en 'pedido' (nuevo caso)
        pedidoData = response['pedido'] as Map<String, dynamic>;
      } else if (response.containsKey('id_pedido')) {
        // Formato directo del pedido
        pedidoData = response;
      } else if (response.containsKey('id')) {
        // Formato con 'id' en lugar de 'id_pedido'
        pedidoData = Map<String, dynamic>.from(response);
        // Convertir 'id' a 'id_pedido' si es necesario
        if (!pedidoData.containsKey('id_pedido') &&
            pedidoData.containsKey('id')) {
          pedidoData['id_pedido'] = pedidoData['id'];
        }
      } else if (response.containsKey('id_envio')) {
        // Formato de información de envío - preservar productos y resumen originales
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
      } else {
        print('❌ Formato de respuesta no reconocido para pedido ID: $id');
        print('📦 Estructura de respuesta: ${response.toString()}');
        return null;
      }

      // ... existing code ...
      // Trazas de diagnóstico: claves y valores relevantes
      try {
        print(
            '🧪 [DIAGN] obtenerPedidoPorId($id) keys: ${pedidoData.keys.toList()}');
        print(
            '🧪 [DIAGN] tipo_entrega=${pedidoData['tipo_entrega']} | tipo=${pedidoData['tipo']} | metodo_pago=${pedidoData['metodo_pago']} | id_envio=${pedidoData['id_envio']}');

        final d1 = pedidoData['direccion']?.toString();
        final d2 = pedidoData['direccion_envio']?.toString();
        final d3 = pedidoData['direccion_cliente']?.toString();
        print(
            '🧪 [DIAGN] direccion=${d1 != null ? d1.substring(0, d1.length > 120 ? 120 : d1.length) : 'null'}');
        print(
            '🧪 [DIAGN] direccion_envio=${d2 != null ? d2.substring(0, d2.length > 120 ? 120 : d2.length) : 'null'}');
        print(
            '🧪 [DIAGN] direccion_cliente=${d3 != null ? d3.substring(0, d3.length > 120 ? 120 : d3.length) : 'null'}');
      } catch (_) {
        // Evitar errores por substring en trazas
      }

      // Merge de dirección desde pedido local si el backend no la trae
      final idxLocal = _pedidos.indexWhere((p) => p.id == id);
      if (idxLocal != -1) {
        final pedidoLocal = _pedidos[idxLocal];
        final tieneDireccionLocal =
            pedidoLocal.clienteObj?.direccionEntrega != null;
        final tieneClienteObjBackend = pedidoData['clienteObj'] != null;
        if (!tieneClienteObjBackend && tieneDireccionLocal) {
          try {
            pedidoData['clienteObj'] = pedidoLocal.clienteObj?.toJson();
            print(
                '🔄 [DIAGN] Merge clienteObj desde local para pedido $id: dirección inyectada en pedidoData');
          } catch (e) {
            print('⚠️ [DIAGN] Falló merge de clienteObj local: $e');
          }
        }
      } else {
        print(
            'ℹ️ [DIAGN] No hay pedido local para merge de dirección en ID $id');
      }

      // Mapear con heurística de tipo de entrega
      final pedido = _mapApiToPedido(pedidoData);

      // CORREGIDO: Actualizar ambas listas para mantener sincronización SOLO si actualizarLocal es true
      if (actualizarLocal) {
        final idx = _pedidos.indexWhere((p) => p.id == pedido.id);
        final idxOriginales =
            _pedidosOriginales.indexWhere((p) => p.id == pedido.id);

        if (idx == -1) {
          _pedidos.add(pedido);
        } else {
          _pedidos[idx] = pedido;
        }

        // NUEVO: También actualizar _pedidosOriginales para mantener consistencia
        if (idxOriginales == -1) {
          _pedidosOriginales.add(pedido);
        } else {
          _pedidosOriginales[idxOriginales] = pedido;
        }

        _aplicarFiltros();
        notifyListeners();
      }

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
        final pedidoActualizado = Pedido(
          id: _pedidos[index].id,
          cliente: _pedidos[index].cliente,
          estado: nuevoEstado,
          tipoEntrega: _pedidos[index].tipoEntrega,
          total: _pedidos[index].total,
          metodoPago: _pedidos[index].metodoPago,
          productos: _pedidos[index].productos,
          resumen: _pedidos[index].resumen,
          // ... existing code ...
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

        // Sincronizar también la lista original
        final idxOriginales = _pedidosOriginales.indexWhere((p) => p.id == id);
        if (idxOriginales != -1) {
          _pedidosOriginales[idxOriginales] = pedidoActualizado;
        }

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
      // Llamar al nuevo endpoint del backend para actualizar el estado del producto
      final response = await _apiService.updateEstadoProducto(
        pedidoId: pedidoId,
        productoId: int.parse(productoId),
        estado: nuevoEstado,
      );

      if (response['success'] == true) {
        // SOLUCIÓN OPTIMIZADA: Usar directamente la respuesta actualizada del backend
        // El backend ya devuelve productos y resumen actualizados
        print('🔄 Actualizando pedido con datos del backend...');

        // Buscar el pedido en ambas listas
        final idx = _pedidos.indexWhere((p) => p.id == pedidoId);
        final idxOriginales =
            _pedidosOriginales.indexWhere((p) => p.id == pedidoId);

        if (idx != -1) {
          // Crear datos actualizados del pedido combinando respuesta del backend
          final pedidoActual = _pedidos[idx];

          // CORREGIDO: Usar 'total' en lugar de 'total_pedido'
          final totalActualizado =
              response['totales']?['total'] ?? pedidoActual.total;

          final pedidoData = {
            ...pedidoActual.toJson(),
            'id_pedido': pedidoId,
            'productos': response['productos'],
            'resumen': response['resumen'],
          };

          // Mapear el pedido actualizado
          final pedidoActualizado = _mapApiToPedido(pedidoData);

          // Actualizar en ambas listas
          _pedidos[idx] = pedidoActualizado;
          if (idxOriginales != -1) {
            _pedidosOriginales[idxOriginales] = pedidoActualizado;
          }

          // Aplicar filtros y notificar
          _aplicarFiltros();
          notifyListeners();

          print(
              '✅ Pedido actualizado con resumen del backend: Total=${pedidoActualizado.resumen.total}');
          print(
              '📊 Totales actualizados: Subtotal=${response['totales']?['subtotal']}, Total=${totalActualizado}');
          return true;
        } else {
          // Si no encontramos el pedido localmente, recargar desde la API
          print('⚠️ Pedido no encontrado localmente, recargando desde API...');
          await obtenerPedidoPorId(pedidoId);
          return true;
        }
      }
      return false;
    } catch (e) {
      _error = 'Error al actualizar producto: $e';
      notifyListeners();
      return false;
    }
  }

  // Nuevo método para sustitución completa
  Future<bool> sustituirProducto(
    int pedidoId,
    String productoId,
    int idProductoSustituto,
    double cantidad, {
    String? observaciones,
  }) async {
    try {
      /*  print('🔄 [PROVIDER] Iniciando sustitución...');
      print('   - Pedido ID: $pedidoId');
      print('   - Producto ID: $productoId');
      print('   - Producto sustituto ID: $idProductoSustituto');
      print('   - Cantidad: $cantidad');*/

      final response = await _apiService.sustituirProducto(
        pedidoId: pedidoId,
        productoId: int.parse(productoId),
        idProductoSustituto: idProductoSustituto,
        cantidad: cantidad,
        observaciones: observaciones,
      );

      if (response['success'] == true) {
        print('✅ [PROVIDER] Sustitución exitosa, actualizando pedido...');

        // Actualizar el pedido con los datos del backend
        final idx = _pedidos.indexWhere((p) => p.id == pedidoId);
        final idxOriginales =
            _pedidosOriginales.indexWhere((p) => p.id == pedidoId);

        print('   - Índice en _pedidos: $idx');
        print('   - Índice en _pedidosOriginales: $idxOriginales');

        if (idx != -1) {
          final pedidoActual = _pedidos[idx];

          final totalActualizado =
              response['resumen']?['total'] ?? pedidoActual.total;

          final pedidoData = {
            'id_pedido': pedidoActual.id,
            'nombre_cliente': pedidoActual.cliente,
            'estado': pedidoActual.estado,
            'tipo_entrega': pedidoActual.tipoEntrega,
            'total': totalActualizado,
            'metodo_pago': pedidoActual.metodoPago,
            'productos': response['productos'] ?? {},
            'resumen': {
              'subtotal': response['resumen']?['subtotal'] ??
                  pedidoActual.resumen.subtotal,
              'total': totalActualizado,
              'total_productos': response['resumen']?['total_productos'] ??
                  pedidoActual.resumen.totalProductos,
              'total_items': response['resumen']?['total_items'] ??
                  pedidoActual.resumen.totalItems,
              'descuentos': response['resumen']?['descuentos'] ??
                  pedidoActual.resumen.descuentos,
              'impuestos': response['resumen']?['impuestos'] ??
                  pedidoActual.resumen.impuestos,
              'gastos_envio': response['resumen']?['gastos_envio'] ??
                  pedidoActual.resumen.gastosEnvio,
            },
            'id_envio': pedidoActual.idEnvio,
            'estado_desc': pedidoActual.estadoDesc,
            'observaciones': pedidoActual.observaciones,
            'franja': pedidoActual.franja,
            'fecha_pedido': pedidoActual.fechaPedido?.toIso8601String(),
            'fecha_entrega_estimada':
                pedidoActual.fechaEntregaEstimada?.toIso8601String(),
            'franja_horaria': pedidoActual.franjaHoraria,
            'cliente': pedidoActual.clienteObj?.toJson(),
            'observaciones_generales': pedidoActual.observacionesGenerales,
            'estado_pago': pedidoActual.estadoPago,
            'repartidor': pedidoActual.repartidor,
            'vehiculo': pedidoActual.vehiculo,
            'codigo_recogida': pedidoActual.codigoRecogida,
            'tiempo_estimado_llegada': pedidoActual.tiempoEstimadoLlegada,
          };

          final pedidoActualizado = _mapApiToPedido(pedidoData);

          _pedidos[idx] = pedidoActualizado;
          if (idxOriginales != -1) {
            _pedidosOriginales[idxOriginales] = pedidoActualizado;
          }

          _aplicarFiltros();
          notifyListeners();
          print('✅ [PROVIDER] Pedido actualizado y listeners notificados');
        } else {
          print('⚠️ [PROVIDER] No se encontró el pedido en las listas');
        }

        return true;
      } else {
        print('❌ [PROVIDER] Backend retornó success=false');
        return false;
      }
    } catch (e) {
      print('💥 [PROVIDER] Excepción capturada: $e');
      print('📍 [PROVIDER] Tipo de error: ${e.runtimeType}');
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

  // Helper: Resolver tipo de entrega
  String _resolverTipoEntrega(Map<String, dynamic> pedidoData) {
    final raw = (pedidoData['tipo_entrega'] ?? pedidoData['tipo'])
        ?.toString()
        .toLowerCase()
        .trim();

    // Normalización estrica a 'domicilio' o 'recogida'
    if (raw != null && raw.isNotEmpty) {
      // Valores que consideramos entrega a domicilio/reparto
      const domicilioVals = [
        'domicilio',
        'reparto',
        'delivery',
        'asignado',
        'en_reparto',
        'en reparto'
      ];
      // Valores que consideramos recogida en tienda
      const recogidaVals = [
        'recogida',
        'tienda',
        'store',
        'pickup',
        'click & collect',
        'click&collect'
      ];

      if (domicilioVals.contains(raw)) {
        print('🚚 [TIPO] Normalizado a "domicilio" desde "$raw"');
        return 'domicilio';
      }
      if (recogidaVals.contains(raw)) {
        print('🏪 [TIPO] Normalizado a "recogida" desde "$raw"');
        return 'recogida';
      }

      // Si el backend envía algo desconocido, deducimos usando heurísticas
      print('ℹ️ [TIPO] Valor no estándar "$raw", aplicando heurísticas');
      final metodoPago =
          pedidoData['metodo_pago']?.toString().toLowerCase() ?? '';
      final keywordsDomicilio = [
        'envio',
        'envío',
        'domicilio',
        'reparto',
        'delivery'
      ];
      final keywordsRecogida = [
        'recogida',
        'tienda',
        'store',
        'pickup',
        'click & collect'
      ];

      if (keywordsDomicilio.any((k) => metodoPago.contains(k))) {
        print('🚚 [TIPO] Deducido "domicilio" por método de pago: $metodoPago');
        return 'domicilio';
      }
      if (keywordsRecogida.any((k) => metodoPago.contains(k))) {
        print('🏪 [TIPO] Deducido "recogida" por método de pago: $metodoPago');
        return 'recogida';
      }

      // Fallback a domicilio: mejor geocodificar que perder ubicación
      print('ℹ️ [TIPO] Fallback a "domicilio" (raw="$raw")');
      return 'domicilio';
    }

    // Si no viene tipo, aplicamos heurísticas
    final tieneEnvio = pedidoData['id_envio'] != null;
    final tieneDireccion = pedidoData['direccion'] != null ||
        pedidoData['direccion_envio'] != null ||
        pedidoData['direccion_cliente'] != null;
    if (tieneEnvio || tieneDireccion) {
      print('🚚 [TIPO] Deducido "domicilio" por id_envio/dirección');
      return 'domicilio';
    }

    final metodoPago =
        pedidoData['metodo_pago']?.toString().toLowerCase() ?? '';
    final keywordsDomicilio = [
      'envio',
      'envío',
      'domicilio',
      'reparto',
      'delivery'
    ];
    final keywordsRecogida = [
      'recogida',
      'tienda',
      'store',
      'pickup',
      'click & collect'
    ];

    if (keywordsDomicilio.any((k) => metodoPago.contains(k))) {
      print('🚚 [TIPO] Deducido "domicilio" por método de pago: $metodoPago');
      return 'domicilio';
    }
    if (keywordsRecogida.any((k) => metodoPago.contains(k))) {
      print('🏪 [TIPO] Deducido "recogida" por método de pago: $metodoPago');
      return 'recogida';
    }

    print('ℹ️ [TIPO] Fallback a "domicilio" (no se pudo inferir tipo_entrega)');
    return 'domicilio';
  }

  // Mapear datos de API a modelo Pedido
  Pedido _mapApiToPedido(Map<String, dynamic> pedidoData) {
    // Debug específico para el pedido 543
    final pedidoId =
        int.tryParse(pedidoData['id_pedido']?.toString() ?? '0') ?? 0;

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
        // Determinar la categoría final a usar
        String categoriaFinal =
            productosAgrupados.containsKey(categoria) ? categoria : 'OTROS';

        // Debug: mostrar qué categorías llegan del JSON
        // print(            '🔍 [DEBUG CATEGORIZACIÓN] Categoría del JSON: "$categoria" -> Categoría final: "$categoriaFinal"');

        if (productosLista is List) {
          for (var prodData in productosLista) {
            // Usar el mapeo automático de JSON en lugar de mapeo manual
            if (prodData is Map<String, dynamic>) {
              try {
                // IMPORTANTE: Agregar la categoría al producto antes del mapeo
                prodData['categoria'] = categoriaFinal;
                // Validar y limpiar datos antes del mapeo
                final datosLimpios = _limpiarDatosProducto(prodData);
                final producto = Producto.fromJson(datosLimpios);

                // Mantener la agrupación por categoría usando la categoría final calculada
                productosMapeados.add(producto);
                productosAgrupados[categoriaFinal]!.add(producto);
              } catch (e) {
                print('❌ Error al mapear producto: $e');
                print('📦 Datos del producto problemático: $prodData');
                // Continuar con el siguiente producto en lugar de fallar completamente
                continue;
              }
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

    // Debug: log raw observaciones_bultos before decoding
    print(
        '🔍 [DEBUG MAPEO] observaciones_bultos raw: ${pedidoData['observaciones_bultos']}');
    print('🔍 [DEBUG MAPEO] pedidoData keys: ${pedidoData.keys.toList()}');
    print('🔍 [DEBUG MAPEO] pedido ID: ${pedidoData['id_pedido']}');

    return Pedido(
      id: pedidoId,
      cliente: pedidoData['nombre_cliente'] ?? 'Cliente no especificado',
      estado:
          _mapearEstadoDescriptivoAId(pedidoData['estado'] ?? 'desconocido'),
      tipoEntrega: _resolverTipoEntrega(pedidoData),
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
      clienteObj: (() {
        // LOG MUY VISIBLE PARA DEPURACIÓN
        print(
            '🚨🚨🚨 PROCESANDO CLIENTE PARA PEDIDO ${pedidoData['id_pedido']} 🚨🚨🚨');
        print('🔍 [DEBUG] clienteObj raw: ${pedidoData['clienteObj']}');
        print(
            '🔍 [DEBUG] clienteObj type: ${pedidoData['clienteObj'].runtimeType}');

        if (pedidoData['clienteObj'] != null &&
            pedidoData['clienteObj'] is Map<String, dynamic>) {
          print(
              '🔍 [DEBUG] Usando Cliente.fromJson con: ${pedidoData['clienteObj']}');
          return Cliente.fromJson(
              pedidoData['clienteObj'] as Map<String, dynamic>);
        } else {
          print('🔍 [DEBUG] Construyendo Cliente manualmente');
          // Construir Cliente con dirección parseada desde el HTML 'direccion'
          final direccionParsed = _parseDireccionHtml(pedidoData['direccion'] ??
              pedidoData['direccion_envio'] ??
              pedidoData['direccion_cliente']);
          return Cliente(
            id: pedidoData['cliente_id']?.toString() ??
                pedidoData['id_cliente']?.toString() ??
                '0',
            nombre: (pedidoData['cliente_nombre'] != null &&
                    pedidoData['cliente_apellidos'] != null)
                ? '${pedidoData['cliente_nombre']} ${pedidoData['cliente_apellidos']}'
                : pedidoData['nombre_cliente'] ?? 'Cliente no especificado',
            email: pedidoData['cliente_email'] ?? '',
            telefono: pedidoData['cliente_telefono'] ?? '',
            direccionEntrega: direccionParsed,
          );
        }
      })(),
      observacionesGenerales: pedidoData['observaciones_generales'] ?? '',
      observacionesBultos:
          _decodificarObservacionesBultos(pedidoData['observaciones_bultos']),
      estadoPago: pedidoData['estado_pago'] ?? '',
      repartidor: pedidoData['repartidor'] ?? '',
      vehiculo: pedidoData['vehiculo'] ?? '',
      codigoRecogida: pedidoData['codigo_recogida'] ?? '',
      tiempoEstimadoLlegada: pedidoData['tiempo_estimado_llegada'],
    );
  }

  // Limpiar filtros

  // ... existing code ...
  void limpiarFiltros() {
    _filtroEstado = 'todos';
    _filtroTipoEntrega = 'todos';
    _filtroFranjaHoraria = 'todos';
    _busqueda = '';
    // Restaurar la base desde originales
    _pedidos = List.from(_pedidosOriginales);
    _aplicarFiltros();
    notifyListeners();
  }
  // ... existing code ...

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

  // NUEVO: Agregar producto a un pedido
  Future<Pedido?> agregarProductoAPedido({
    required int pedidoId,
    required int idProducto,
    double cantidad = 1.0,
    double? precioUnitario,
  }) async {
    try {
      await _apiService.addProductoAPedido(
        pedidoId: pedidoId,
        idProducto: idProducto,
        cantidad: cantidad,
        precioUnitario: precioUnitario,
      );

      // Refrescar el pedido desde la API para traer productos/resumen actualizados
      final pedidoActualizado = await obtenerPedidoPorId(pedidoId);
      _aplicarFiltros();
      notifyListeners();
      return pedidoActualizado;
    } catch (e) {
      _error = 'Error al agregar producto al pedido: $e';
      notifyListeners();
      return null;
    }
  }

  // NUEVO: Limpiar datos de producto para evitar errores de casting
  Map<String, dynamic> _limpiarDatosProducto(Map<String, dynamic> prodData) {
    final datosLimpios = Map<String, dynamic>.from(prodData);

    // Asegurar que los campos numéricos requeridos tengan valores válidos
    datosLimpios['id'] = _asegurarInt(prodData['id']);
    datosLimpios['idPedido'] =
        _asegurarInt(prodData['idPedido'] ?? prodData['id_pedido']);
    datosLimpios['idProducto'] =
        _asegurarInt(prodData['idProducto'] ?? prodData['id_producto']);
    datosLimpios['cantidad'] = _asegurarDouble(prodData['cantidad']);
    datosLimpios['precioUnidad'] =
        _asegurarDouble(prodData['precioUnidad'] ?? prodData['precio_unidad']);
    datosLimpios['iva'] = _asegurarDouble(prodData['iva']);
    datosLimpios['subtotal'] = _asegurarDouble(prodData['subtotal']);
    datosLimpios['accionCompra'] =
        _asegurarInt(prodData['accionCompra'] ?? prodData['accion_compra']);
    datosLimpios['idTambo'] =
        _asegurarInt(prodData['idTambo'] ?? prodData['id_tambo']);

    // Asegurar que los campos de texto tengan valores válidos
    datosLimpios['detalles'] = prodData['detalles']?.toString() ?? '';
    datosLimpios['referencia'] = prodData['referencia']?.toString() ?? '';
    datosLimpios['textoWeb'] = prodData['textoWeb']?.toString() ??
        prodData['texto_web']?.toString() ??
        '';

    // NUEVO: Mapear el campo estado_preparacion del JSON
    datosLimpios['estadoPreparacion'] =
        prodData['estado_preparacion']?.toString() ?? 'pendiente';

    // NUEVO: Mapear otros campos faltantes del JSON
    datosLimpios['ean'] = prodData['eans']?.toString();
    datosLimpios['categoriaTamboId'] = _asegurarInt(prodData['categoria_id']);
    datosLimpios['categoriaNombre'] = prodData['categoria_nombre']?.toString();
    datosLimpios['categoriaDescripcion'] =
        prodData['categoria_descripcion']?.toString();
    datosLimpios['categoria'] = prodData['categoria']?.toString();
    datosLimpios['productoSustitutoId'] =
        prodData['producto_sustituto_id']?.toString();
    datosLimpios['productoSustitutoNombre'] =
        prodData['producto_sustituto_nombre']?.toString();
    datosLimpios['productoSustitutoSku'] =
        prodData['producto_sustituto_sku']?.toString();
    datosLimpios['productoSustitutoPrecio'] =
        prodData['producto_sustituto_precio']?.toString();

    return datosLimpios;
  }

  // Métodos auxiliares para asegurar tipos correctos
  int _asegurarInt(dynamic valor) {
    if (valor == null) return 0;
    if (valor is int) return valor;
    if (valor is double) return valor.toInt();
    if (valor is String) return int.tryParse(valor) ?? 0;
    return 0;
  }

  double _asegurarDouble(dynamic valor) {
    if (valor == null) return 0.0;
    if (valor is double) return valor;
    if (valor is int) return valor.toDouble();
    if (valor is String) return double.tryParse(valor) ?? 0.0;
    return 0.0;
  }

  // Helper: Convertir JSON de bultos a formato texto legible
  String _convertirBultosATexto(Map<String, dynamic> bultosJson) {
    final seco = bultosJson['seco'] ?? 0;
    final refrigerado = bultosJson['refrigerado'] ?? 0;
    final congelado = bultosJson['congelado'] ?? 0;
    final otro = bultosJson['otro'] ?? 0;
    final total = seco + refrigerado + congelado + otro;

    return 'Seco: $seco\nRefrigerado: $refrigerado\nCongelado: $congelado\nOtros: $otro\nTotal Bultos: $total';
  }

  // Helper: Decodificar observaciones de bultos validando JSON y manejando doble codificación
  String? _decodificarObservacionesBultos(dynamic observacionesBultos) {
    print('🔍 [DEBUG BULTOS PROVIDER] Input: $observacionesBultos');
    print(
        '🔍 [DEBUG BULTOS PROVIDER] Type: ${observacionesBultos.runtimeType}');

    if (observacionesBultos == null ||
        observacionesBultos.toString().isEmpty ||
        observacionesBultos.toString() == 'null') {
      print(
          '🔍 [DEBUG BULTOS PROVIDER] Returning null - empty, null input, or string "null"');
      return null;
    }

    try {
      String rawData = observacionesBultos.toString();
      print('🔍 [DEBUG BULTOS PROVIDER] Raw data: $rawData');

      // Si ya está en formato texto legible, devolverlo directamente
      if (rawData.contains('Seco:') && rawData.contains('Total Bultos:')) {
        print(
            '🔍 [DEBUG BULTOS PROVIDER] Already in text format, returning as is');
        return rawData;
      }

      // Si está doblemente codificado (empieza y termina con comillas)
      if (rawData.startsWith('"') && rawData.endsWith('"')) {
        print(
            '🔍 [DEBUG BULTOS PROVIDER] Detected double encoding, decoding...');
        // Primer decode: convierte el string JSON escapado a string normal
        rawData = json.decode(rawData);
        print('🔍 [DEBUG BULTOS PROVIDER] After first decode: $rawData');
      }

      // Intentar decodificar como JSON y convertir a formato texto
      final bultosJson = json.decode(rawData) as Map<String, dynamic>;
      print(
          '🔍 [DEBUG BULTOS PROVIDER] JSON decoded successfully: $bultosJson');

      final textoLegible = _convertirBultosATexto(bultosJson);
      print(
          '🔍 [DEBUG BULTOS PROVIDER] Converted to text format: $textoLegible');

      return textoLegible;
    } catch (e) {
      print(
          '🔍 [DEBUG BULTOS PROVIDER] Error al decodificar observaciones_bultos: $e');
      return null;
    }
  }

  bool _esBase64(String s) {
    if (s.isEmpty || s.length % 4 != 0) return false;
    final reg = RegExp(r'^[A-Za-z0-9+/=]+$');
    return reg.hasMatch(s);
  }

  // NUEVO: Método para actualizar observaciones de bultos
  Future<Object> actualizarObservacionesBultos(
      int pedidoId, String observacionesBultos) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final success = await _apiService.actualizarObservacionesBultos(
        pedidoId,
        observacionesBultos,
      );

      if (success == true) {
        // Recargar el pedido desde la API para reflejar los cambios
        await obtenerPedidoPorId(pedidoId);
        _aplicarFiltros();
      }

      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _error = 'Error al actualizar observaciones de bultos: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ========================================
  // MÉTODOS DE DEVOLUCIONES INTEGRADOS
  // ========================================

  // Procesar devolución de productos
  Future<bool> procesarDevolucion({
    required int pedidoId,
    required int importeDevolucion, // Cambiado a int para recibir céntimos
    //required List<Map<String, dynamic>> productos,
    String? motivo,
  }) async {
    print(
        '🔍 INICIO procesarDevolucion - pedidoId: $pedidoId, importe: $importeDevolucion, motivo: $motivo');
    try {
      print('🔍 Llamando a _apiService.procesarDevolucion...');
      final response = await _apiService.procesarDevolucion(
        pedidoId: pedidoId,
        importeDevolucion: importeDevolucion,
        motivo: motivo,
      );
      print('✅ Respuesta recibida: $response');
      print('✅ Tipo de respuesta: ${response.runtimeType}');
      print('✅ Contenido de respuesta: ${response.toString()}');

      if (response['success'] == true) {
        print('✅ Devolución procesada con éxito');
        await obtenerPedidoPorId(pedidoId);
        return true;
      } else {
        // Si la API devuelve un error lógico (success: false)
        final errorMap = response['error'] as Map<String, dynamic>?;
        final errorMessage = errorMap?['error_detalle'] ??
            errorMap?['mensaje'] ??
            'Error desconocido desde la API';
        print('❌ La API devolvió un error: $errorMessage');
        _error = 'Error al procesar devolución: $errorMessage';
        notifyListeners();
        return false;
      }
    } on ApiException catch (e) {
      print('❌ Error de API al procesar devolución: ${e.message}');
      // Extraer el mensaje de error detallado del JSON si está disponible
      String errorMessage = e.message;
      _error = 'Error al procesar devolución: $errorMessage';
      notifyListeners();
      return false;
    } catch (e, stackTrace) {
      print('❌ Error inesperado al procesar devolución: $e');
      print('❌ Stack trace: $stackTrace');
      _error = 'Error inesperado: $e';
      notifyListeners();
      return false;
    }
  }

  // Consultar devolución específica
  Future<Map<String, dynamic>?> consultarDevolucion({
    required int pedidoId,
    required int devolucionId,
  }) async {
    try {
      final response = await _apiService.consultarDevolucion(
        pedidoId: pedidoId,
        devolucionId: devolucionId,
      );
      return response['devolucion'];
    } catch (e) {
      print('❌ Error al consultar devolución: $e');
      return null;
    }
  }

  // Obtener devoluciones por pedido
  Future<List<Devolucion>> getDevolucionesPorPedido(int pedidoId) async {
    try {
      final response = await _apiService.getDevolucionesPorPedido(pedidoId);

      if (response['success'] == true && response['devoluciones'] != null) {
        final List<dynamic> devolucionesJson = response['devoluciones'];
        return devolucionesJson
            .map((json) => Devolucion.fromJson(json))
            .toList();
      }

      return [];
    } catch (e) {
      print('❌ Error al obtener devoluciones: $e');
      return [];
    }
  }

  // Obtener historial de devoluciones
  Future<List<Map<String, dynamic>>> obtenerHistorialDevoluciones(
      int pedidoId) async {
    try {
      final response = await _apiService.obtenerHistorialDevoluciones(pedidoId);
      return List<Map<String, dynamic>>.from(response['devoluciones'] ?? []);
    } catch (e) {
      print('❌ Error al obtener historial de devoluciones: $e');
      return [];
    }
  }

  /// Obtener todas las devoluciones con paginación
  Future<void> obtenerTodasLasDevoluciones({
    int page = 1,
    int limit = 20,
    String? estado,
  }) async {
    try {
      _isLoadingDevoluciones = true;
      _errorDevoluciones = null;
      notifyListeners();

      final response = await _apiService.getHistorialDevoluciones(
        page: page,
        limit: limit,
        estado: estado,
      );

      if (response['devoluciones'] != null) {
        _devoluciones = (response['devoluciones'] as List)
            .map((item) => Devolucion.fromJson(item))
            .toList();
      } else if (response['data'] != null) {
        _devoluciones = (response['data'] as List)
            .map((item) => Devolucion.fromJson(item))
            .toList();
      }

      _isLoadingDevoluciones = false;
      notifyListeners();
    } catch (e) {
      _isLoadingDevoluciones = false;
      _errorDevoluciones = 'Error al obtener devoluciones: $e';
      notifyListeners();
    }
  }

  /// Obtener devoluciones de un pedido específico
  Future<List<Devolucion>> obtenerDevolucionesPorPedido(int pedidoId) async {
    try {
      final response = await _apiService.getDevolucionesPorPedido(pedidoId);

      List<dynamic>? lista;
      if (response['devoluciones'] != null) {
        lista = response['devoluciones'] as List;
      } else if (response['data'] != null) {
        lista = response['data'] as List;
      }

      if (lista != null) {
        final devolucionesPedido =
            lista.map((item) => Devolucion.fromJson(item)).toList();

        _actualizarDevolucionesEnLista(devolucionesPedido);
        notifyListeners();

        return devolucionesPedido;
      }
      return [];
    } catch (e) {
      _errorDevoluciones = 'Error al obtener devoluciones del pedido: $e';
      notifyListeners();
      return [];
    }
  }

  // Actualizar estado de devolución
  Future<bool> actualizarEstadoDevolucion({
    required int pedidoId,
    required int devolucionId,
    required String nuevoEstado,
  }) async {
    try {
      final response = await _apiService.actualizarEstadoDevolucion(
        pedidoId: pedidoId,
        devolucionId: devolucionId,
        nuevoEstado: nuevoEstado,
      );
      return response['success'] == true;
    } catch (e) {
      print('❌ Error al actualizar estado de devolución: $e');
      return false;
    }
  }

  /// Verificar si un pedido tiene devoluciones
  bool tieneDevoluciones(int pedidoId) {
    return _devoluciones.any((d) => d.pedidoId == pedidoId);
  }

  /// Verificar si un pedido tiene devoluciones pendientes
  bool tieneDevolucionesPendientes(int pedidoId) {
    return _devoluciones.any((d) => d.pedidoId == pedidoId && d.esPendiente);
  }

  /// Calcular total devuelto para un pedido
  double getTotalDevueltoPorPedido(int pedidoId) {
    return _devoluciones
        .where((d) => d.pedidoId == pedidoId && d.esCompletada)
        .fold(0.0, (sum, d) => sum + d.importeDevolucion);
  }

  /// Método privado para actualizar devoluciones en la lista principal
  void _actualizarDevolucionesEnLista(List<Devolucion> nuevasDevoluciones) {
    for (final nuevaDevolucion in nuevasDevoluciones) {
      final index = _devoluciones.indexWhere((d) => d.id == nuevaDevolucion.id);
      if (index != -1) {
        _devoluciones[index] = nuevaDevolucion;
      } else {
        _devoluciones.add(nuevaDevolucion);
      }
    }
  }

  /// Limpiar datos de devoluciones
  void limpiarDevoluciones() {
    _devoluciones.clear();
    _errorDevoluciones = null;
    notifyListeners();
  }

  // Método para establecer manualmente el estado de loading
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Parser de la dirección HTML (fallback cuando clienteObj no trae direccionEntrega)
  DireccionEntrega? _parseDireccionHtml(dynamic raw) {
    if (raw == null) return null;
    try {
      String s = raw.toString();

      // Reemplazar saltos de línea HTML por separadores y eliminar etiquetas
      s = s.replaceAll('<br>', '\n').replaceAll('<br/>', '\n');
      s = s.replaceAll(RegExp(r'<[^>]+>'), '\n');
      s = s.replaceAll(RegExp(r'\s+'), ' ').trim();

      // Dividir por nueva línea y limpiar
      final lines = s
          .split(RegExp(r'[\n\r]'))
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();

      // Filtrar líneas no relevantes (Piso, Puerta, Escalera, Bloque, Urbanización, Teléfono)
      bool _isMetaLine(String l) {
        final ll = l.toLowerCase();
        return ll.contains('piso:') ||
            ll.contains('puerta:') ||
            ll.contains('escalera:') ||
            ll.contains('bloque:') ||
            ll.contains('urbanización:') ||
            ll.contains('urbanizacion:') ||
            ll.startsWith('tlf') ||
            ll.contains('teléfono') ||
            ll.contains('telefono');
      }

      final relevantes = lines.where((l) => !_isMetaLine(l)).toList();

      // Heurística: primera línea relevante tras el nombre es la calle
      // Buscar una línea que contenga dígitos o 'nº' como candidata de calle
      String calle = '';
      for (final l in relevantes) {
        final ll = l.toLowerCase();
        final isNameLine =
            ll.contains('strong'); // por si queda rastro del strong
        final looksStreet = RegExp(r'\d').hasMatch(ll) ||
            ll.contains('nº') ||
            ll.contains('num');
        if (!isNameLine && looksStreet) {
          calle = l;
          break;
        }
      }
      if (calle.isEmpty && relevantes.length >= 2) {
        // Fallback: tomar la segunda línea relevante como calle
        calle = relevantes[1];
      } else if (calle.isEmpty && relevantes.isNotEmpty) {
        // Fallback final
        calle = relevantes.first;
      }

      // Buscar ciudad, priorizando Cáceres si está presente
      String ciudad = relevantes.firstWhere(
          (l) => l.toLowerCase().contains('cáceres'),
          orElse: () => '');

      // Defaults solicitados: ciudad/provincia 'Cáceres' y país 'España'
      ciudad = ciudad.isNotEmpty ? ciudad : 'Cáceres';
      final provincia = 'Cáceres';
      final pais = 'España';

      // Intentar extraer CP (5 dígitos) si aparece en alguna línea
      String codigoPostal = '';
      for (final l in relevantes) {
        final match = RegExp(r'\b\d{5}\b').firstMatch(l);
        if (match != null) {
          codigoPostal = match.group(0)!;
          break;
        }
      }

      // Normalizar calle: quitar duplicidades y espacios finales
      calle = calle.replaceAll(RegExp(r'\s+'), ' ').trim();
      calle = calle.replaceAll(RegExp(r',\s*$'), '');

      final direccion = DireccionEntrega(
        calle: calle,
        ciudad: ciudad,
        codigoPostal: codigoPostal,
        provincia: provincia,
        pais: pais,
      );

      print(
          '🧭 [PROVIDER] Dirección parseada desde HTML: "${direccion.calle}, ${direccion.codigoPostal}, ${direccion.ciudad}, ${direccion.provincia}, ${direccion.pais}"');
      return direccion;
    } catch (e) {
      print('❌ [PROVIDER] Error parseando dirección HTML: $e');
      return null;
    }
  }

  // NUEVO: Limpiar recursos
  @override
  void dispose() {
    _debounceTimer?.cancel();
    _limpiarCache();
    super.dispose();
  }
}
