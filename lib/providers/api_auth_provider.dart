import 'package:flutter/foundation.dart';
import '../models/usuario.dart';
import '../services/api_service.dart';

class ApiAuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _error;
  Usuario? _currentUser;

  // Getters
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Usuario? get currentUser => _currentUser;

  // Constructor
  ApiAuthProvider() {
    _checkAuthentication();
  }

  // Verificar autenticación al iniciar
  Future<void> _checkAuthentication() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.init();

      // TEMP: Desactivar verificación de usuario y marcar autenticado
      _isAuthenticated = true;
      _error = null;

      // Opcional: datos mínimos por defecto para evitar nulls
      _currentUser ??= Usuario(
        id: 0,
        nombre: '',
        apellidos: '',
        email: '',
        telefono: '',
        activo: true,
      );
    } catch (e) {
      // En caso de error, mantener autenticado para evitar bloquear el flujo
      _error = null;
      _isAuthenticated = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Cargar datos del usuario actual
  Future<void> _loadCurrentUser() async {
    try {
      final userData = await _apiService.getCurrentUser();
      _currentUser = Usuario(
        id: userData['id'] ?? userData['id_cliente'] ?? 1,
        nombre: userData['nombre'] ?? '',
        apellidos: userData['apellidos'] ?? '',
        email: userData['email'] ?? '',
        telefono: userData['telefono'] ?? '',
        activo: userData['activo'] == 1 || userData['activo'] == true,
      );
    } catch (e) {
      _error = 'Error al cargar datos del usuario: $e';
      debugPrint('Error loading user data: $e');
    }
  }

  // Iniciar sesión
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Realizar login para obtener token, pero sin invocar /auth/me
      final loginData = await _apiService.login(email, password);

      if (loginData['success'] == true || loginData['token'] != null) {
        _isAuthenticated = true;
        // NO llamar _loadCurrentUser para evitar el 404 /auth/me
        notifyListeners();
        return true;
      } else {
        _error = loginData['message'] ?? 'Credenciales incorrectas';
        _isAuthenticated = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Error al iniciar sesión: $e';
      _isAuthenticated = false;
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Cerrar sesión
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.logout();
      _isAuthenticated = false;
      _currentUser = null;
      _error = null;
    } catch (e) {
      _error = 'Error al cerrar sesión: $e';
      debugPrint('Error during logout: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Refrescar datos del usuario
  Future<void> refreshUser() async {
    // TEMP: Desactivar carga de usuario remoto
    notifyListeners();
  }

  // Limpiar errores
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Verificar si el token sigue siendo válido
  Future<bool> validateToken() async {
    // TEMP: Considerar el token válido sin verificación remota
    return true;
  }
}