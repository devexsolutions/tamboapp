import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as sqflite;
import 'package:path/path.dart';
// Import para web
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import '../models/preparacion_estado.dart';
import '../models/pedido.dart';

// Import condicional para Platform (solo para plataformas no-web)
import 'dart:io' if (dart.library.html) 'dart:html' as platform;

class PreparacionPersistenceService {
  static final PreparacionPersistenceService _instance =
      PreparacionPersistenceService._internal();
  factory PreparacionPersistenceService() => _instance;
  PreparacionPersistenceService._internal();

  Database? _database;
  final Completer<Database> _dbCompleter = Completer<Database>();

  Future<Database> get database async {
    if (kIsWeb) {
      throw UnsupportedError('Base de datos local no soportada en web');
    }
    
    if (_database != null) return _database!;
    if (_dbCompleter.isCompleted) return _dbCompleter.future;

    _database = await _initDatabase();
    _dbCompleter.complete(_database!);
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Inicializar según la plataforma
    if (kIsWeb) {
      // Para web, usar sqflite_common_ffi_web
      databaseFactory = databaseFactoryFfiWeb;
    } else if (defaultTargetPlatform == TargetPlatform.windows ||
               defaultTargetPlatform == TargetPlatform.linux ||
               defaultTargetPlatform == TargetPlatform.macOS) {
      // Para escritorio, usar sqflite_common_ffi
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    // Para Android/iOS, usar la implementación por defecto (no cambiar databaseFactory)

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'preparacion_tambo.db');

    // Usar openDatabase directamente (funciona para todas las plataformas)
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    // Tabla principal de estados de preparación
    await db.execute('''
      CREATE TABLE preparacion_estados (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pedido_id INTEGER NOT NULL,
        producto_id INTEGER NOT NULL,
        estado TEXT NOT NULL,
        comentario TEXT,
        importe_afectado REAL NOT NULL,
        timestamp TEXT NOT NULL,
        sincronizado INTEGER DEFAULT 0,
        producto_sustituto_id TEXT,
        cantidad_despachada REAL,
        UNIQUE(pedido_id, producto_id)
      )
    ''');

    // Tabla de resúmenes de preparación
    await db.execute('''
      CREATE TABLE preparacion_resumenes (
        pedido_id INTEGER PRIMARY KEY,
        importe_original REAL NOT NULL,
        importe_no_disponible REAL NOT NULL,
        importe_final REAL NOT NULL,
        total_productos INTEGER NOT NULL,
        productos_servidos INTEGER NOT NULL,
        productos_no_disponibles INTEGER NOT NULL,
        productos_sustituidos INTEGER NOT NULL,
        productos_pendientes INTEGER NOT NULL,
        ultima_actualizacion TEXT NOT NULL
      )
    ''');

    // Índices para optimizar consultas
    await db.execute(
        'CREATE INDEX idx_pedido_id ON preparacion_estados(pedido_id)');
    await db.execute('CREATE INDEX idx_estado ON preparacion_estados(estado)');
    await db.execute(
        'CREATE INDEX idx_sincronizado ON preparacion_estados(sincronizado)');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Manejar actualizaciones de esquema en el futuro
  }

  // Guardar estado de un producto
  Future<int> guardarEstadoProducto(PreparacionEstado estado) async {
    if (kIsWeb) {
      // En web, solo mantener en memoria
      return 0;
    }
    final db = await database;

    final map = {
      'pedido_id': estado.pedidoId,
      'producto_id': estado.productoId,
      'estado': estado.estado,
      'comentario': estado.comentario,
      'importe_afectado': estado.importeAfectado,
      'timestamp': estado.timestamp.toIso8601String(),
      'sincronizado': estado.sincronizado ? 1 : 0,
      'producto_sustituto_id': estado.productoSustitutoId,
      'cantidad_despachada': estado.cantidadDespachada,
    };

    return await db.insert(
      'preparacion_estados',
      map,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Recuperar estados de preparación de un pedido
  Future<List<PreparacionEstado>> obtenerEstadosPreparacion(
      int pedidoId) async {
    if (kIsWeb) {
      return [];
    }
    final db = await database;

    final List<Map<String, dynamic>> maps = await db.query(
      'preparacion_estados',
      where: 'pedido_id = ?',
      whereArgs: [pedidoId],
      orderBy: 'timestamp DESC',
    );

    return maps.map((map) => _mapToPreparacionEstado(map)).toList();
  }

  // Obtener estado específico de un producto
  Future<PreparacionEstado?> obtenerEstadoProducto(
      int pedidoId, int productoId) async {
    final db = await database;

    final List<Map<String, dynamic>> maps = await db.query(
      'preparacion_estados',
      where: 'pedido_id = ? AND producto_id = ?',
      whereArgs: [pedidoId, productoId],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return _mapToPreparacionEstado(maps.first);
  }

  // Calcular y guardar resumen de preparación
  Future<void> actualizarResumenPreparacion(int pedidoId, Pedido pedido) async {
    final estados = await obtenerEstadosPreparacion(pedidoId);

    final importeOriginal = pedido.resumen.total;
    final importeNoDisponible = estados
        .where((e) => e.esNoDisponible)
        .fold(0.0, (sum, e) => sum + e.importeAfectado);

    final productosServidos = estados.where((e) => e.esDespachado).length;
    final productosNoDisponibles =
        estados.where((e) => e.esNoDisponible).length;
    final productosSustituidos = estados.where((e) => e.esSustituido).length;
    final productosPendientes = pedido.productos.length - estados.length;

    final resumen = ResumenPreparacion(
      pedidoId: pedidoId,
      importeOriginal: importeOriginal,
      importeNoDisponible: importeNoDisponible,
      importeFinal: importeOriginal - importeNoDisponible,
      totalProductos: pedido.productos.length,
      productosServidos: productosServidos,
      productosNoDisponibles: productosNoDisponibles,
      productosSustituidos: productosSustituidos,
      productosPendientes: productosPendientes,
      ultimaActualizacion: DateTime.now(),
    );

    await _guardarResumen(resumen);
  }

  Future<void> _guardarResumen(ResumenPreparacion resumen) async {
    final db = await database;

    final map = {
      'pedido_id': resumen.pedidoId,
      'importe_original': resumen.importeOriginal,
      'importe_no_disponible': resumen.importeNoDisponible,
      'importe_final': resumen.importeFinal,
      'total_productos': resumen.totalProductos,
      'productos_servidos': resumen.productosServidos,
      'productos_no_disponibles': resumen.productosNoDisponibles,
      'productos_sustituidos': resumen.productosSustituidos,
      'productos_pendientes': resumen.productosPendientes,
      'ultima_actualizacion': resumen.ultimaActualizacion.toIso8601String(),
    };

    await db.insert(
      'preparacion_resumenes',
      map,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Obtener resumen de preparación
  Future<ResumenPreparacion?> obtenerResumenPreparacion(int pedidoId) async {
    final db = await database;

    final List<Map<String, dynamic>> maps = await db.query(
      'preparacion_resumenes',
      where: 'pedido_id = ?',
      whereArgs: [pedidoId],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return _mapToResumenPreparacion(maps.first);
  }

  // Obtener estados pendientes de sincronización
  Future<List<PreparacionEstado>>
      obtenerEstadosPendientesSincronizacion() async {
    final db = await database;

    final List<Map<String, dynamic>> maps = await db.query(
      'preparacion_estados',
      where: 'sincronizado = ?',
      whereArgs: [0],
      orderBy: 'timestamp ASC',
    );

    return maps.map((map) => _mapToPreparacionEstado(map)).toList();
  }

  // Marcar estado como sincronizado
  Future<void> marcarComoSincronizado(int estadoId) async {
    final db = await database;

    await db.update(
      'preparacion_estados',
      {'sincronizado': 1},
      where: 'id = ?',
      whereArgs: [estadoId],
    );
  }

  // Limpiar datos antiguos
  Future<void> limpiarDatosAntiguos({int diasAntiguedad = 30}) async {
    final db = await database;
    final fechaLimite = DateTime.now().subtract(Duration(days: diasAntiguedad));

    await db.delete(
      'preparacion_estados',
      where: 'timestamp < ? AND sincronizado = 1',
      whereArgs: [fechaLimite.toIso8601String()],
    );

    await db.delete(
      'preparacion_resumenes',
      where: 'ultima_actualizacion < ?',
      whereArgs: [fechaLimite.toIso8601String()],
    );
  }

  // Métodos de mapeo
  PreparacionEstado _mapToPreparacionEstado(Map<String, dynamic> map) {
    return PreparacionEstado(
      id: map['id'],
      pedidoId: map['pedido_id'],
      productoId: map['producto_id'],
      estado: map['estado'],
      comentario: map['comentario'],
      importeAfectado: map['importe_afectado'],
      timestamp: DateTime.parse(map['timestamp']),
      sincronizado: map['sincronizado'] == 1,
      productoSustitutoId: map['producto_sustituto_id'],
      cantidadDespachada: map['cantidad_despachada'],
    );
  }

  ResumenPreparacion _mapToResumenPreparacion(Map<String, dynamic> map) {
    return ResumenPreparacion(
      pedidoId: map['pedido_id'],
      importeOriginal: map['importe_original'],
      importeNoDisponible: map['importe_no_disponible'],
      importeFinal: map['importe_final'],
      totalProductos: map['total_productos'],
      productosServidos: map['productos_servidos'],
      productosNoDisponibles: map['productos_no_disponibles'],
      productosSustituidos: map['productos_sustituidos'],
      productosPendientes: map['productos_pendientes'],
      ultimaActualizacion: DateTime.parse(map['ultima_actualizacion']),
    );
  }

  // Cerrar base de datos
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
