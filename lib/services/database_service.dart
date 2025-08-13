import 'package:mysql1/mysql1.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  MySqlConnection? _conn;
  bool _isConnected = false;

  // Configuración de la base de datos
  final String _host = 'supertambofbo.azuanetsem.com';
  final int _port = 3306;
  final String _db = 'supertambo';
  final String _user = 'stambo';
  final String _password = 'Z2SjhQj9ej4_*jmg';

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  Future<MySqlConnection> get connection async {
    if (_conn != null && _isConnected) {
      return _conn!;
    }

    final settings = ConnectionSettings(
      host: _host,
      port: _port,
      user: _user,
      password: _password,
      db: _db,
    );

    try {
      _conn = await MySqlConnection.connect(settings);
      _isConnected = true;
      return _conn!;
    } catch (e) {
      _isConnected = false;
      throw Exception('Error al conectar con la base de datos: $e');
    }
  }

  Future<void> closeConnection() async {
    if (_conn != null && _isConnected) {
      await _conn!.close();
      _isConnected = false;
    }
  }
}