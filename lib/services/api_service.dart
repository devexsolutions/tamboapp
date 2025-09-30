import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'https://joseantoniocampos.pro/api';
  static const String _tokenKey = 'auth_token';

  // Singleton
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal() {
    print('🔧 ApiService: Inicializado con debug mode: $_debugMode');
  }

  String? _token;
  bool _debugMode = true; // Siempre usar API real

  // Control del modo debug
  void setDebugMode(bool enabled) {
    _debugMode = enabled;
    print('🔧 ApiService: Debug mode ${enabled ? 'enabled' : 'disabled'}');
  }

  bool get isDebugMode => _debugMode;

  // Verificar si hay token
  bool get hasToken => _token != null;

  // Métodos de logging para debug
  void _logRequest(String method, String url, Map<String, String> headers,
      [String? body]) {
    if (!_debugMode) return;

    // print('🚀 API REQUEST');
    // print('Method: $method');
    // print('URL: $url');
    // print('Headers: ${_sanitizeHeaders(headers)}');
    // if (body != null) {
    //   print('Body: ${_sanitizeBody(body)}');
    // }
    // print('─' * 50);
  }

  void _logResponse(http.Response response) {
    if (!_debugMode) return;

    // final body = utf8.decode(response.bodyBytes);
    // print('📥 API RESPONSE');
    // print('Status: ${response.statusCode}');
    // print('Headers: ${response.headers}');
    // print('Body: ${_formatJson(body)}');
    // print('─' * 50);
  }

  void _logError(String operation, dynamic error) {
    if (!_debugMode) return;

    print('❌ API ERROR');
    print('Operation: $operation');
    print('Error: $error');
    print('─' * 50);
  }

  // Sanitizar headers para no mostrar tokens completos
  Map<String, String> _sanitizeHeaders(Map<String, String> headers) {
    final sanitized = Map<String, String>.from(headers);
    if (sanitized.containsKey('Authorization')) {
      final auth = sanitized['Authorization']!;
      if (auth.startsWith('Bearer ')) {
        final token = auth.substring(7);
        sanitized['Authorization'] = 'Bearer ${token.substring(0, 10)}...';
      }
    }
    return sanitized;
  }

  // Sanitizar body para no mostrar passwords
  String _sanitizeBody(String body) {
    try {
      final data = json.decode(body);
      if (data is Map && data.containsKey('password')) {
        data['password'] = '***';
      }
      return json.encode(data);
    } catch (e) {
      return body;
    }
  }

  // Formatear JSON para mejor legibilidad
  String _formatJson(String jsonString) {
    try {
      final data = json.decode(jsonString);
      return JsonEncoder.withIndent('  ').convert(data);
    } catch (e) {
      return jsonString;
    }
  }

  // Headers comunes
  Map<String, String> get _headers {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }

    return headers;
  }

  // Inicializar token desde SharedPreferences
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
  }

  // Guardar token
  Future<void> _saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  // Eliminar token
  Future<void> _removeToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // Manejar respuestas HTTP
  dynamic _handleResponse(http.Response response) {
    _logResponse(response);

    final body = utf8.decode(response.bodyBytes);
    final data = json.decode(body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    } else {
      String errorMessage = 'Error desconocido';
      if (data['error'] is String) {
        errorMessage = data['error'];
      } else if (data['error'] is Map) {
        errorMessage = data['error']?['error_detalle'] ?? data['error']?['mensaje'] ?? 'Error desconocido';
      }

      throw ApiException(
        message: errorMessage,
        statusCode: response.statusCode,
        response: data, // Guardar la respuesta completa
      );
    }
  }

  // AUTENTICACIÓN

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final url = '$baseUrl/auth';
      final body = json.encode({
        'email': email,
        'password': password,
      });

      // _logRequest('POST', url, _headers, body);

      final response = await http.post(
        Uri.parse(url),
        headers: _headers,
        body: body,
      );

      final data = _handleResponse(response);

      if (data['token'] != null) {
        await _saveToken(data['token']);
      }

      return data;
    } catch (e) {
      _logError('login', e);
      throw _handleError(e);
    }
  }

  Future<void> logout() async {
    try {
      final url = '$baseUrl/auth/logout';

      // _logRequest('POST', url, _headers);

      final response = await http.post(
        Uri.parse(url),
        headers: _headers,
      );

      // _logResponse(response);
    } catch (e) {
      _logError('logout', e);
      // Ignorar errores de logout
    } finally {
      await _removeToken();
    }
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      final url = '$baseUrl/auth/me';

      // _logRequest('GET', url, _headers);

      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      );

      return _handleResponse(response);
    } catch (e) {
      _logError('getCurrentUser', e);
      throw _handleError(e);
    }
  }

  // PEDIDOS

  Future<Map<String, dynamic>> getPedidos({
    int page = 1,
    int limit = 20,
    String? search,
    String? estado,
    String? tipoEntrega,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (estado != null && estado.isNotEmpty) {
        queryParams['estado'] = estado;
      }
      if (tipoEntrega != null && tipoEntrega.isNotEmpty) {
        queryParams['tipo_entrega'] = tipoEntrega;
      }

      /* final uri = Uri.parse('$baseUrl/pedidos').replace(
        queryParameters: queryParams,
      );*/

      final uri = Uri.parse('$baseUrl/pedidos');

      // _logRequest('GET', uri.toString(), _headers);

      final response = await http.get(uri, headers: _headers);
      return _handleResponse(response);
    } catch (e) {
      _logError('getPedidos', e);
      throw _handleError(e);
    }
  }

  Future<List<dynamic>> searchPedidos(String query) async {
    try {
      final uri = Uri.parse('$baseUrl/pedidos/search').replace(
        queryParameters: {'q': query},
      );
      final response = await http.get(uri, headers: _headers);

      final data = _handleResponse(response);
      return data['pedidos'] ?? [];
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getPedidoById(int id) async {
    try {
      final url = '$baseUrl/pedidos/$id';

      // _logRequest('GET', url, _headers);

      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      );

      return _handleResponse(response);
    } catch (e) {
      _logError('getPedidoById', e);
      throw _handleError(e);
    }
  }

  // Actualizar estado de pedido
  Future<Map<String, dynamic>> updatePedidoStatus(
    int pedidoId,
    String nuevoEstado,
  ) async {
    try {
      final url = '$baseUrl/pedidos/$pedidoId/estado';
      final body = json.encode({'estado': nuevoEstado});

      // _logRequest('PUT', url, _headers, body);

      final response = await http.put(
        Uri.parse(url),
        headers: _headers,
        body: body,
      );

      return _handleResponse(response);
    } catch (e) {
      _logError('updatePedidoStatus', e);
      throw ApiException(
        message: 'Error al actualizar estado del pedido: $e',
        statusCode: 0,
      );
    }
  }

  // Actualizar observaciones de bultos
  Future<Map<String, dynamic>> actualizarObservacionesBultos(
    int pedidoId,
    String bultos,
  ) async {
    try {
      final url = '$baseUrl/pedidos/$pedidoId/bultos';
      final body = json.encode({
        'observaciones_bultos':
            bultos, // Enviar texto directamente, sin json.encode
      });

      // _logRequest('PUT', url, _headers, body);

      final response = await http.put(
        Uri.parse(url),
        headers: _headers,
        body: body,
      );

      return _handleResponse(response);
    } catch (e) {
      _logError('actualizarObservacionesBultos', e);
      throw ApiException(
        message: 'Error al actualizar observaciones de bultos: $e',
        statusCode: 0,
      );
    }
  }

  // CLIENTES

  Future<Map<String, dynamic>> getClientes({
    int page = 1,
    int limit = 20,
    bool? activo,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (activo != null) queryParams['activo'] = activo ? '1' : '0';

      final uri =
          Uri.parse('$baseUrl/clientes').replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: _headers);

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<dynamic>> searchClientes(String query) async {
    try {
      final uri = Uri.parse('$baseUrl/clientes/search').replace(
        queryParameters: {'q': query},
      );
      final response = await http.get(uri, headers: _headers);

      final data = _handleResponse(response);
      return data['clientes'] ?? [];
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getClienteById(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/clientes/$id'),
        headers: _headers,
      );

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // PRODUCTOS

  Future<Map<String, dynamic>> getProductos({
    int page = 1,
    int limit = 20,
    String? categoria,
    bool? activo,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (categoria != null) queryParams['categoria'] = categoria;
      if (activo != null) queryParams['activo'] = activo ? '1' : '0';

      final uri =
          Uri.parse('$baseUrl/productos').replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: _headers);

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<dynamic>> searchProductos(String query) async {
    try {
      // print('🚀 TRAZA: Construyendo URL de búsqueda');
      final uri = Uri.parse('$baseUrl/productos/search').replace(
        queryParameters: {'q': query},
      );
      // print('🌐 TRAZA: URL final: $uri');

      // print('📡 TRAZA: Enviando petición HTTP GET');
      final response = await http.get(uri, headers: _headers);
      // print('📥 TRAZA: Respuesta recibida - Status: ${response.statusCode}');

      final data = _handleResponse(response);
      // print(
      //     '📊 TRAZA: Datos procesados: ${data['productos']?.length ?? 0} productos');
      return data['productos'] ?? [];
    } catch (e) {
      print('💥 TRAZA: Error en API Service: $e');
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getProductoByBarcode(String barcode) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/productos/barcode/$barcode'),
        headers: _headers,
      );

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // CATEGORÍAS

  Future<Map<String, dynamic>> getCategorias() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/categorias'),
        headers: _headers,
      );

      // _logRequest('GET', '$baseUrl/categorias', _headers);
      // _logResponse(response);

      return _handleResponse(response);
    } catch (e) {
      _logError('getCategorias', e);
      throw _handleError(e);
    }
  }

  // ESTADÍSTICAS

  Future<Map<String, dynamic>> getEstadisticasGenerales({
    String? fechaInicio,
    String? fechaFin,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (fechaInicio != null) queryParams['fecha_inicio'] = fechaInicio;
      if (fechaFin != null) queryParams['fecha_fin'] = fechaFin;

      final uri = Uri.parse('$baseUrl/estadisticas')
          .replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: _headers);

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/estadisticas/dashboard'),
        headers: _headers,
      );

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getEstadisticasCategorias({
    String? fechaInicio,
    String? fechaFin,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (fechaInicio != null) queryParams['fecha_inicio'] = fechaInicio;
      if (fechaFin != null) queryParams['fecha_fin'] = fechaFin;

      final uri = Uri.parse('$baseUrl/estadisticas/categorias')
          .replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: _headers);

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getEstadisticasVentas({
    String periodo = 'mes',
    String? fechaInicio,
    String? fechaFin,
  }) async {
    try {
      final queryParams = <String, String>{'periodo': periodo};
      if (fechaInicio != null) queryParams['fecha_inicio'] = fechaInicio;
      if (fechaFin != null) queryParams['fecha_fin'] = fechaFin;

      final uri = Uri.parse('$baseUrl/estadisticas/ventas')
          .replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: _headers);

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Obtener mapeo de categorías por IDs de tambo
  Future<Map<String, dynamic>> getMapeoCategoriasById(
      List<int> idsTambo) async {
    try {
      final body = json.encode({'ids_tambo': idsTambo});

      final response = await http.post(
        Uri.parse('$baseUrl/categorias/mapeo'),
        headers: _headers,
        body: body,
      );

      // _logRequest('POST', '$baseUrl/categorias/mapeo', _headers, body);
      // _logResponse(response);

      return _handleResponse(response);
    } catch (e) {
      _logError('getMapeoCategoriasById', e);
      throw _handleError(e);
    }
  }

  // Manejo de errores
  Exception _handleError(dynamic error) {
    if (error is ApiException) {
      return error;
    } else if (error is http.ClientException) {
      return ApiException(message: 'Error de conexión', statusCode: 0);
    } else {
      return ApiException(message: 'Error desconocido: $error', statusCode: 0);
    }
  }

  // SUSTITUCIONES

  Future<Map<String, dynamic>> createSustitucion({
    required int idSustituido,
    required int idSustituto,
    required int idEnvio,
    required double cantidad,
    required double precio,
    required double iva,
  }) async {
    try {
      final body = json.encode({
        'id_sustituido': idSustituido, // ID del producto original
        'id_sustituto': idSustituto, // ID del producto sustituto
        'id_envio': idEnvio, // ID del envío
        'cantidad': cantidad, // Cantidad a sustituir
        'precio': precio, // Precio del producto sustituto
        'iva': iva, // IVA del producto sustituto
      });

      // print('✅ Contenido body que envío: ${body}');
      // print('   Producto sustituido: ${idSustituido}');
      // print('   Producto sustituto: ${idSustituto}');
      // print('   Cantidad: ${cantidad}');
      // print('   Id Envio: ${idEnvio}');
      // print('   Precio: ${precio}');
      // print('   iva: ${iva}');

      // _logRequest('POST', '$baseUrl/sustituciones', _headers, body);

      final response = await http.post(
        Uri.parse('$baseUrl/sustituciones'),
        headers: _headers,
        body: body,
      );

      return _handleResponse(response);
    } catch (e) {
      _logError('createSustitucion', e);
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getSustitucionesByEnvio(int idEnvio) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/sustituciones/envio/$idEnvio'),
        headers: _headers,
      );

      return _handleResponse(response);
    } catch (e) {
      _logError('getSustitucionesByEnvio', e);
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateSustitucion(
    int id,
    Map<String, dynamic> data,
  ) async {
    try {
      final body = json.encode(data);

      // _logRequest('PUT', '$baseUrl/sustituciones/$id', _headers, body);

      final response = await http.put(
        Uri.parse('$baseUrl/sustituciones/$id'),
        headers: _headers,
        body: body,
      );

      return _handleResponse(response);
    } catch (e) {
      _logError('updateSustitucion', e);
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> deleteSustitucion(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/sustituciones/$id'),
        headers: _headers,
      );

      return _handleResponse(response);
    } catch (e) {
      _logError('deleteSustitucion', e);
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> addProductoAPedido({
    required int pedidoId,
    required int idProducto,
    double cantidad = 1.0,
    double? precioUnitario,
  }) async {
    try {
      final url = '$baseUrl/pedidos/$pedidoId/productos';
      final body = json.encode({
        'id_producto': idProducto,
        'cantidad': cantidad,
        if (precioUnitario != null) 'precio_unitario': precioUnitario,
      });

      // _logRequest('POST', url, _headers, body);

      final response = await http.post(
        Uri.parse(url),
        headers: _headers,
        body: body,
      );

      return _handleResponse(response);
    } catch (e) {
      _logError('addProductoAPedido', e);
      throw ApiException(
        message: 'Error al añadir producto al pedido: $e',
        statusCode: 0,
      );
    }
  }

  // Nuevo método en ApiService
  Future<Map<String, dynamic>> updateEstadoProducto({
    required int pedidoId,
    required int productoId,
    required String estado,
  }) async {
    try {
      final url = '$baseUrl/pedidos/$pedidoId/productos/$productoId/estado';
      final body = json.encode({
        'estado': estado,
      });

      // _logRequest('PUT', url, _headers, body);

      final response = await http.put(
        Uri.parse(url),
        headers: _headers,
        body: body,
      );

      return _handleResponse(response);
    } catch (e) {
      _logError('updateEstadoProducto', e);
      throw ApiException(
        message: 'Error al actualizar estado del producto: $e',
        statusCode: 0,
      );
    }
  }

  // Nuevo método para sustitución completa
  Future<Map<String, dynamic>> sustituirProducto({
    required int pedidoId,
    required int productoId,
    required int idProductoSustituto,
    required double cantidad,
    String? observaciones,
  }) async {
    try {
      final body = json.encode({
        'id_producto_sustituto': idProductoSustituto,
        'cantidad': cantidad,
        'observaciones': observaciones,
      });

      // _logRequest(
      //     'PUT',
      //     '$baseUrl/pedidos/$pedidoId/productos/$productoId/sustituir',
      //     _headers,
      //     body);

      final response = await http.put(
        Uri.parse('$baseUrl/pedidos/$pedidoId/productos/$productoId/sustituir'),
        headers: _headers,
        body: body,
      );

      return _handleResponse(response);
    } catch (e) {
      _logError('sustituirProducto', e);
      throw _handleError(e);
    }
  }
  // DEVOLUCIONES

  // Procesar una devolución
  Future<Map<String, dynamic>> procesarDevolucion({
    required int pedidoId,
    required int importeDevolucion, // Cambiado a int para recibir céntimos
    //required List<Map<String, dynamic>> productos,
    String? motivo,
  }) async {
    try {
      final body = json.encode({
        //'productos': productos,
        'importe_devolucion': importeDevolucion,
        'motivo': motivo,
      });

      _logRequest(
          'POST', '$baseUrl/pedidos/$pedidoId/devoluciones', _headers, body);

      final response = await http.post(
        Uri.parse('$baseUrl/pedidos/$pedidoId/devoluciones'),
        headers: _headers,
        body: body,
      );
      print('Response status: ${response.statusCode}');
      try {
        print('Response body: ${response.body}');
      } catch (e) {
        print('Error decoding response body as UTF-8: $e');
        print('Response body bytes: ${response.bodyBytes}');
      }
      // print('✅ Respuesta recibida en API SERVICE REEMBOLSO: $bdr');
      return _handleResponse(response);
    } catch (e) {
      _logError('procesarDevolucion', e);
      throw _handleError(e);
    }
  }

  // Consultar una devolución específica
  Future<Map<String, dynamic>> consultarDevolucion({
    required int pedidoId,
    required int devolucionId,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/pedidos/$pedidoId/devoluciones/$devolucionId'),
        headers: _headers,
      );

      return _handleResponse(response);
    } catch (e) {
      _logError('consultarDevolucion', e);
      throw _handleError(e);
    }
  }

  // Obtener historial de devoluciones de un pedido
  Future<Map<String, dynamic>> obtenerHistorialDevoluciones(
      int pedidoId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/pedidos/$pedidoId/devoluciones'),
        headers: _headers,
      );

      return _handleResponse(response);
    } catch (e) {
      _logError('obtenerHistorialDevoluciones', e);
      throw _handleError(e);
    }
  }

  // Actualizar estado de una devolución
  Future<Map<String, dynamic>> actualizarEstadoDevolucion({
    required int pedidoId,
    required int devolucionId,
    required String nuevoEstado,
  }) async {
    try {
      final body = json.encode({'estado': nuevoEstado});

      final response = await http.put(
        Uri.parse(
            '$baseUrl/pedidos/$pedidoId/devoluciones/$devolucionId/estado'),
        headers: _headers,
        body: body,
      );

      return _handleResponse(response);
    } catch (e) {
      _logError('actualizarEstadoDevolucion', e);
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getHistorialDevoluciones({
    int page = 1,
    int limit = 20,
    String? estado,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (estado != null && estado.isNotEmpty) {
        queryParams['estado'] = estado;
      }

      final uri = Uri.parse('$baseUrl/devoluciones').replace(
        queryParameters: queryParams,
      );

      final response = await http.get(uri, headers: _headers);
      return _handleResponse(response);
    } catch (e) {
      _logError('getHistorialDevoluciones', e);
      throw _handleError(e);
    }
  }

  // Método faltante para obtener devoluciones de un pedido específico
  Future<Map<String, dynamic>> getDevolucionesPorPedido(int pedidoId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/pedidos/$pedidoId/devoluciones'),
        headers: _headers,
      );

      return _handleResponse(response);
    } catch (e) {
      _logError('getDevolucionesPorPedido', e);
      throw _handleError(e);
    }
  }
}

// Excepción personalizada para errores de API
class ApiException implements Exception {
  final String message;
  final int statusCode;
  final Map<String, dynamic>? response;

  ApiException({required this.message, required this.statusCode, this.response});

  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}
