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
      
      // En modo debug, simular autenticación exitosa
      if (_apiService.isDebugMode && _apiService.hasToken) {
        print('🔧 ApiAuthProvider: Modo debug detectado, simulando autenticación exitosa');
        _isAuthenticated = true;
        _currentUser = Usuario(
           id: 1,
           nombre: 'Usuario Demo',
           apellidos: 'Apellido Demo',
           email: 'demo@tambo.com',
           telefono: '123456789',
           activo: true,
         );
      } else {
        // Intentar obtener el usuario actual para verificar si el token es válido
        try {
          await _loadCurrentUser();
          _isAuthenticated = true;
        } catch (e) {
          // Si falla al cargar el usuario, no está autenticado
          _isAuthenticated = false;
        }
      }
    } catch (e) {
      _error = 'Error al verificar autenticación: $e';
      _isAuthenticated = false;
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
      final loginData = await _apiService.login(email, password);
      
      if (loginData['success'] == true) {
        _isAuthenticated = true;
        
        // Cargar datos del usuario
        await _loadCurrentUser();
        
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
    if (_isAuthenticated) {
      await _loadCurrentUser();
      notifyListeners();
    }
  }

  // Limpiar errores
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Verificar si el token sigue siendo válido
  Future<bool> validateToken() async {
    try {
      await _loadCurrentUser();
      return true;
    } catch (e) {
      _isAuthenticated = false;
      _currentUser = null;
      notifyListeners();
      return false;
    }
  }
}