import 'package:flutter/foundation.dart';
import '../models/pedido.dart';
import '../models/preparacion_estado.dart'; // Agregar este import
import '../services/api_service.dart';
import '../services/preparacion_persistence_service.dart';

class ApiPedidosProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final PreparacionPersistenceService _persistenceService = PreparacionPersistenceService(); // Nuevo servicio
  
  List<Pedido> _pedidos = [];
  List<Pedido> _pedidosFiltrados = [];
  bool _isLoading = false;
  String? _error;
  
  // Cache de categorías
  Map<int, String> _categoriasCache = {};
  bool _categoriasLoaded = false;
  
  // Filtros
  String _filtroEstado = 'todos';
  String _filtroTipoEntrega = 'todos';
  String _busqueda = '';

  // Paginación
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalPedidos = 0;
  final int _itemsPerPage = 20;

  // Getters
  List<Pedido> get pedidos => _pedidosFiltrados;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get filtroEstado => _filtroEstado;
  String get filtroTipoEntrega => _filtroTipoEntrega;
  String get busqueda => _busqueda;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalPedidos => _totalPedidos;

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
        print('⚠️ Error al cargar categorías: ${response['error'] ?? 'Respuesta inválida'}');
      }
    } catch (e) {
      print('❌ Error al cargar categorías: $e');
      // No lanzar error, continuar sin categorías
    }
  }
  
  // Cargar pedidos desde la API
  Future<void> cargarPedidos({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _pedidos.clear();
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Cargar categorías primero
      await _cargarCategorias();
      
      final response = await _apiService.getPedidos(
        page: _currentPage,
        limit: _itemsPerPage,
        estado: _filtroEstado != 'todos' ? _filtroEstado : null,
      );

      final List<dynamic> pedidosData = response['pedidos'] ?? [];
      final pagination = response['pagination'] ?? {};

      // Convertir datos de API a modelos Pedido
      final nuevosPedidos =
          pedidosData.map((data) => _mapApiToPedido(data)).toList();

      if (refresh) {
        _pedidos = nuevosPedidos;
      } else {
        _pedidos.addAll(nuevosPedidos);
      }
      
      // NUEVO: Aplicar estados guardados localmente
      await _aplicarEstadosLocales();

      // Actualizar información de paginación
      _totalPages = pagination['total_pages'] ?? 1;
      _totalPedidos = pagination['total'] ?? 0;

      _aplicarFiltros();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Error al cargar los pedidos: $e';
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // NUEVO: Método para aplicar estados guardados localmente
  Future<void> _aplicarEstadosLocales() async {
    for (int i = 0; i < _pedidos.length; i++) {
      final pedido = _pedidos[i];
      final estadosGuardados = await _persistenceService.obtenerEstadosPreparacion(pedido.id);
      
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
  
  // Cargar más pedidos (paginación)
  Future<void> cargarMasPedidos() async {
    if (_currentPage < _totalPages && !_isLoading) {
      _currentPage++;
      await cargarPedidos();
    }
  }

  // Buscar pedidos
  Future<void> buscarPedidos(String query) async {
    _busqueda = query;

    if (query.isEmpty) {
      await cargarPedidos(refresh: true);
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final pedidosData = await _apiService.searchPedidos(query);
      _pedidos = pedidosData.map((data) => _mapApiToPedido(data)).toList();
      _aplicarFiltros();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Error en la búsqueda: $e';
      _isLoading = false;
      notifyListeners();
    }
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
        if (!pedidoData.containsKey('id_pedido') && pedidoData.containsKey('id')) {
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
          'resumen': response['resumen'] ?? {
            'subtotal': 0.0,
            'total_productos': 0,
            'total_items': 0,
            'descuentos': 0.0,
            'impuestos': 0.0,
            'gastos_envio': 0.0,
            'total': 0.0
          }
        };
        
        print('📦 Productos preservados: ${(response['productos'] as List?)?.length ?? 0}');
        print('📦 Resumen preservado: ${response['resumen'] != null ? 'Sí' : 'No'}');
      } else {
        print('❌ Formato de respuesta no reconocido para pedido ID: $id');
        print('📦 Estructura de respuesta: ${response.toString()}');
        return null;
      }
      
      print('📋 Datos del pedido a mapear: $pedidoData');
      final pedido = _mapApiToPedido(pedidoData);
      print('✅ Pedido mapeado exitosamente: ${pedido.id} - ${pedido.cliente}');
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
      final productoIndex = pedido.productos.indexWhere((p) => p.id.toString() == productoId);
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
            idSustituto: int.tryParse(productoSustituto['id_producto']?.toString() ?? '0') ?? 0,
            idEnvio: pedido.idEnvio ?? 0,
            cantidad: cantidadSustitucion ?? producto.cantidad,
            precio: double.tryParse(productoSustituto['precio']?.toString() ?? '0') ?? 0.0,
            iva: double.tryParse(productoSustituto['iva']?.toString() ?? '0') ?? 0.0,
          );
          
          if (sustitucionResponse['success'] == true) {
            print('✅ Sustitución creada exitosamente: ${sustitucionResponse['id']}');
            print('   Producto sustituido: ${sustitucionResponse['producto_sustituido']}');
            print('   Producto sustituto: ${sustitucionResponse['producto_sustituto']}');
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
        cantidad: cantidadSustitucion ?? producto.cantidad, // Usar nueva cantidad si se especifica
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
      
      // Crear pedido actualizado
      final pedidoActualizado = Pedido(
        id: pedido.id,
        cliente: pedido.cliente,
        estado: pedido.estado,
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

  void _aplicarFiltros() {
    _pedidosFiltrados = _pedidos.where((pedido) {
      bool cumpleFiltroEstado =
          _filtroEstado == 'todos' || pedido.estado == _filtroEstado;
      bool cumpleFiltroTipo = _filtroTipoEntrega == 'todos' ||
          pedido.tipoEntrega == _filtroTipoEntrega;
      bool cumpleBusqueda = _busqueda.isEmpty ||
          pedido.id.toString().toLowerCase().contains(_busqueda.toLowerCase()) ||
          pedido.cliente.toLowerCase().contains(_busqueda.toLowerCase()) ||
          (pedido.clienteObj?.nombre.toLowerCase().contains(_busqueda.toLowerCase()) ?? false) ||
          (pedido.clienteObj?.email.toLowerCase().contains(_busqueda.toLowerCase()) ?? false);

      return cumpleFiltroEstado && cumpleFiltroTipo && cumpleBusqueda;
    }).toList();
  }

  // Mapear datos de API a modelo Pedido
  Pedido _mapApiToPedido(Map<String, dynamic> data) {
    print('Mapeando pedido con datos: $data');
    
    // Mapear productos
    final List<Producto> productos = [];
    if (data['productos'] != null && data['productos'] is List) {
      for (var prodData in data['productos']) {
        final idTambo = int.tryParse(prodData['id_tambo']?.toString() ?? '0') ?? 0;
        final categoria = _categoriasCache[idTambo] ?? 'Sin categoría';
        
        productos.add(Producto(
          id: int.tryParse(prodData['id']?.toString() ?? '0') ?? 0,
          idPedido: int.tryParse(prodData['id_pedido']?.toString() ?? '0') ?? 0,
          idProducto: int.tryParse(prodData['id_producto']?.toString() ?? '0') ?? 0,
          detalles: prodData['detalles'] ?? prodData['texto_web'] ?? '',
          cantidad: double.tryParse(prodData['cantidad']?.toString() ?? '0') ?? 0.0,
          precioUnidad: double.tryParse(prodData['precio_unidad']?.toString() ?? '0') ?? 0.0,
          iva: double.tryParse(prodData['iva']?.toString() ?? '0') ?? 0.0,
          subtotal: double.tryParse(prodData['subtotal']?.toString() ?? '0') ?? 0.0,
          accionCompra: int.tryParse(prodData['accion_compra']?.toString() ?? '0') ?? 0,
          servido: prodData['servido']?.toString(),
          referencia: prodData['referencia'] ?? '',
          textoWeb: prodData['texto_web'] ?? '',
          idTambo: idTambo,
          // Campos adicionales para compatibilidad
          nombre: prodData['detalles'] ?? prodData['texto_web'] ?? '',
          sku: prodData['referencia'] ?? '',
          categoria: categoria,
          precioUnitario: double.tryParse(prodData['precio_unidad']?.toString() ?? '0') ?? 0.0,
          codigoBarras: prodData['codigo_barras'] ?? '',
          unidadMedida: 'unidad',
          estadoPreparacion: 'pendiente',
        ));
      }
    }

    // Mapear resumen
    final resumen = ResumenPedido(
      subtotal: double.tryParse(data['resumen']?['subtotal']?.toString() ?? '0') ?? 0.0,
      totalProductos: int.tryParse(data['resumen']?['total_productos']?.toString() ?? '0') ?? 0,
      totalItems: int.tryParse(data['resumen']?['total_items']?.toString() ?? '0') ?? 0,
      descuentos: double.tryParse(data['resumen']?['descuentos']?.toString() ?? '0') ?? 0.0,
      impuestos: double.tryParse(data['resumen']?['impuestos']?.toString() ?? '0') ?? 0.0,
      gastosEnvio: double.tryParse(data['resumen']?['gastos_envio']?.toString() ?? '0') ?? 0.0,
      total: double.tryParse(data['resumen']?['total']?.toString() ?? '0') ?? 0.0,
      // Campos adicionales para compatibilidad
      subtotalProductos: double.tryParse(data['resumen']?['subtotal']?.toString() ?? '0') ?? 0.0,
      iva: double.tryParse(data['resumen']?['impuestos']?.toString() ?? '0') ?? 0.0,
      gastoEnvio: double.tryParse(data['resumen']?['gastos_envio']?.toString() ?? '0') ?? 0.0,
      moneda: 'EUR',
    );

    // Determinar el ID del pedido desde diferentes fuentes
    int pedidoId = 0;
    if (data['id_pedido'] != null) {
      pedidoId = int.tryParse(data['id_pedido'].toString()) ?? 0;
    } else if (productos.isNotEmpty && productos.first.idPedido > 0) {
      // Si no hay id_pedido en el nivel superior, usar el de los productos
      pedidoId = productos.first.idPedido;
    } else if (data['id'] != null) {
      pedidoId = int.tryParse(data['id'].toString()) ?? 0;
    }

    final pedido = Pedido(
      id: pedidoId,
      idEnvio: int.tryParse(data['id_envio']?.toString() ?? '0'),
      cliente: data['cliente']?.toString() ?? 'Cliente no especificado',
      estado: data['estado'] ?? 'pendiente',
      estadoDesc: data['estado_desc'],
      tipoEntrega: data['tipo_entrega'] ?? 'domicilio',
      total: resumen.total, // Usar el total del resumen
      metodoPago: data['metodo_pago'] ?? 'efectivo',
      observaciones: data['observaciones'],
      franja: data['franja'],
      productos: productos,
      resumen: resumen,
      // Campos adicionales para compatibilidad
      fechaPedido: data['fecha_pedido'] != null ? DateTime.tryParse(data['fecha_pedido']) : DateTime.now(),
      fechaEntregaEstimada: data['fecha_entrega'] != null 
          ? DateTime.tryParse(data['fecha_entrega']) 
          : null,
      franjaHoraria: data['franja'],
      observacionesGenerales: data['observaciones'],
      estadoPago: 'pendiente',
    );
    
    print('✅ Pedido mapeado exitosamente: ID=${pedido.id}, Cliente=${pedido.cliente}, Productos=${productos.length}, Total=${resumen.total}€');
    
    // Log adicional para debugging
    if (productos.isNotEmpty) {
      print('📦 Productos mapeados:');
      for (var i = 0; i < productos.length && i < 3; i++) {
        final p = productos[i];
        print('   - ${p.detalles} (${p.cantidad}x${p.precioUnidad}€)');
      }
      if (productos.length > 3) {
        print('   ... y ${productos.length - 3} productos más');
      }
    }
    return pedido;
  }

  // Limpiar filtros
  void limpiarFiltros() {
    _filtroEstado = 'todos';
    _filtroTipoEntrega = 'todos';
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
      final estados = await _persistenceService.obtenerEstadosPreparacion(pedidoId);
      final pedido = _pedidos.firstWhere((p) => p.id == pedidoId);
      
      final totalProductos = pedido.productos.length;
      final productosPreparados = estados.length;
      final productosServidos = estados.where((e) => e.esDespachado).length;
      final productosNoDisponibles = estados.where((e) => e.esNoDisponible).length;
      final productosSustituidos = estados.where((e) => e.esSustituido).length;
      
      final progreso = totalProductos > 0 ? productosPreparados / totalProductos : 0.0;
      final estaCompleto = productosPreparados == totalProductos;
      final estaParcialmentePreparado = productosPreparados > 0 && !estaCompleto;
      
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
}
