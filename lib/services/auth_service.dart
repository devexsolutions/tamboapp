import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tambo_admin/services/database_service.dart';

class AuthService {
  final DatabaseService _db = DatabaseService();
  final String _tokenKey = 'auth_token';
  final String _userIdKey = 'user_id';

  // Encriptar contraseña con SHA-256
  String _encryptPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Iniciar sesión
  Future<bool> login(String email, String password) async {
    try {
      final conn = await _db.connection;
      final encryptedPassword = _encryptPassword(password);

      final results = await conn.query(
        'SELECT id_cliente, email, password FROM azu_clientes WHERE email = ? AND password = ? AND activo = 1',
        [email, encryptedPassword],
      );

      if (results.isNotEmpty) {
        final row = results.first;
        final userId = row['id_cliente'].toString();
        
        // Generar un token simple (en producción usar JWT)
        final token = base64Encode(utf8.encode('$userId:${DateTime.now().millisecondsSinceEpoch}'));
        
        // Guardar token y userId en SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_tokenKey, token);
        await prefs.setString(_userIdKey, userId);
        
        return true;
      }
      return false;
    } catch (e) {
      print('Error en login: $e');
      return false;
    }
  }

  // Cerrar sesión
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userIdKey);
  }

  // Verificar si el usuario está autenticado
  Future<bool> isAuthenticated() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    return token != null;
  }

  // Obtener ID del usuario actual
  Future<String?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userIdKey);
  }
}