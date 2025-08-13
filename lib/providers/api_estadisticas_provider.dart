import 'package:flutter/foundation.dart';
import '../services/api_service.dart';

class ApiEstadisticasProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  bool _isLoading = false;
  String? _error;
  
  // Estadísticas generales
  Map<String, dynamic> _estadisticasGenerales = {};
  
  // Estadísticas del dashboard
  Map<String, dynamic> _estadisticasDashboard = {};
  
  // Estadísticas de categorías
  List<Map<String, dynamic>> _estadisticasCategorias = [];
  
  // Estadísticas de ventas
  List<Map<String, dynamic>> _estadisticasVentas = [];

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, dynamic> get estadisticasGenerales => _estadisticasGenerales;
  Map<String, dynamic> get estadisticasDashboard => _estadisticasDashboard;
  List<Map<String, dynamic>> get estadisticasCategorias => _estadisticasCategorias;
  List<Map<String, dynamic>> get estadisticasVentas => _estadisticasVentas;

  // Getters específicos para estadísticas generales
  int get totalPedidos => _estadisticasGenerales['total_pedidos'] ?? 0;
  int get pedidosPreparando => _estadisticasGenerales['pedidos_preparando'] ?? 0;
  int get pedidosEnReparto => _estadisticasGenerales['pedidos_en_reparto'] ?? 0;
  int get pedidosEntregados => _estadisticasGenerales['pedidos_entregados'] ?? 0;
  double get ingresosTotales => (_estadisticasGenerales['ingresos_totales'] ?? 0).toDouble();
  int get clientesActivos => _estadisticasGenerales['clientes_activos'] ?? 0;

  // Getters específicos para dashboard
  int get pedidosHoy => _estadisticasDashboard['pedidos_hoy'] ?? 0;
  double get ingresosHoy => (_estadisticasDashboard['ingresos_hoy'] ?? 0).toDouble();
  int get pedidosPendientes => _estadisticasDashboard['pedidos_pendientes'] ?? 0;
  int get pedidosMes => _estadisticasDashboard['pedidos_mes'] ?? 0;
  double get ingresosMes => (_estadisticasDashboard['ingresos_mes'] ?? 0).toDouble();
  List<Map<String, dynamic>> get productosTopVentas => 
      List<Map<String, dynamic>>.from(_estadisticasDashboard['productos_top_ventas'] ?? []);
  List<Map<String, dynamic>> get ultimosPedidos => 
      List<Map<String, dynamic>>.from(_estadisticasDashboard['ultimos_pedidos'] ?? []);

  // Inicializar provider
  Future<void> init() async {
    await _apiService.init();
    await cargarEstadisticasGenerales();
    await cargarEstadisticasDashboard();
  }

  // Cargar estadísticas generales
  Future<void> cargarEstadisticasGenerales() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _estadisticasGenerales = await _apiService.getEstadisticasGenerales();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Error al cargar estadísticas generales: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Cargar estadísticas del dashboard
  Future<void> cargarEstadisticasDashboard() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _estadisticasDashboard = await _apiService.getDashboardStats();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Error al cargar estadísticas del dashboard: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Cargar estadísticas de categorías
  Future<void> cargarEstadisticasCategorias() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _apiService.getEstadisticasCategorias();
      _estadisticasCategorias = List<Map<String, dynamic>>.from(data['categorias'] ?? []);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Error al cargar estadísticas de categorías: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Cargar estadísticas de ventas
  Future<void> cargarEstadisticasVentas({
    String periodo = 'day',
    String? fechaInicio,
    String? fechaFin,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _apiService.getEstadisticasVentas(
        periodo: periodo,
        fechaInicio: fechaInicio,
        fechaFin: fechaFin,
      );
      _estadisticasVentas = List<Map<String, dynamic>>.from(data['ventas'] ?? []);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Error al cargar estadísticas de ventas: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Refrescar todas las estadísticas
  Future<void> refresh() async {
    await Future.wait([
      cargarEstadisticasGenerales(),
      cargarEstadisticasDashboard(),
    ]);
  }

  // Limpiar errores
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Obtener estadísticas de pedidos por estado
  Map<String, int> get pedidosPorEstado {
    return {
      'preparando': pedidosPreparando,
      'en_reparto': pedidosEnReparto,
      'entregado': pedidosEntregados,
      'pendiente': _estadisticasGenerales['pedidos_pendientes'] ?? 0,
      'cancelado': _estadisticasGenerales['pedidos_cancelados'] ?? 0,
    };
  }

  // Obtener porcentaje de crecimiento
  double get porcentajeCrecimientoVentas {
    return (_estadisticasDashboard['porcentaje_crecimiento_ventas'] ?? 0).toDouble();
  }

  double get porcentajeCrecimientoPedidos {
    return (_estadisticasDashboard['porcentaje_crecimiento_pedidos'] ?? 0).toDouble();
  }

  // Obtener promedio de pedidos por día
  double get promedioPedidosPorDia {
    return (_estadisticasGenerales['promedio_pedidos_dia'] ?? 0).toDouble();
  }

  // Obtener ticket promedio
  double get ticketPromedio {
    if (totalPedidos > 0) {
      return ingresosTotales / totalPedidos;
    }
    return 0.0;
  }
}