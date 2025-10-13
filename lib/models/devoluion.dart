import 'dart:convert';

/// Modelo para producto no disponible
class ProductoNoDisponible {
  final int id;
  final String nombre;
  final double precio;
  final int cantidad;
  final String? motivo;

  ProductoNoDisponible({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.cantidad,
    this.motivo,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'nombre': nombre,
        'precio': precio,
        'cantidad': cantidad,
        'motivo': motivo,
      };

  factory ProductoNoDisponible.fromJson(Map<String, dynamic> json) =>
      ProductoNoDisponible(
        id: json['id'],
        nombre: json['nombre'],
        precio: (json['precio'] is int)
            ? (json['precio'] as int).toDouble()
            : json['precio'].toDouble(),
        cantidad: json['cantidad'],
        motivo: json['motivo'],
      );
}

/// Modelo para devolución
class Devolucion {
  final int id;
  final int pedidoId;
  final double importeOriginal;
  final double importeDevolucion;
  final List<ProductoNoDisponible> productosNoDisponibles;
  final String estado;
  final String? referenciaDevolucion;
  final DateTime fechaSolicitud;
  final DateTime? fechaProcesamiento;
  final String? observaciones;

  Devolucion({
    required this.id,
    required this.pedidoId,
    required this.importeOriginal,
    required this.importeDevolucion,
    required this.productosNoDisponibles,
    required this.estado,
    this.referenciaDevolucion,
    required this.fechaSolicitud,
    this.fechaProcesamiento,
    this.observaciones,
  });

  factory Devolucion.fromJson(Map<String, dynamic> json) {
    final List<dynamic> productosJson =
        json['productos_no_disponibles'] is String
            ? jsonDecode(json['productos_no_disponibles'])
            : (json['productos_no_disponibles'] ?? []);

    return Devolucion(
      id: json['id'],
      pedidoId: json['pedido_id'],
      importeOriginal: (json['importe_original'] is int)
          ? (json['importe_original'] as int).toDouble()
          : json['importe_original'].toDouble(),
      importeDevolucion: (json['importe_devolucion'] is int)
          ? (json['importe_devolucion'] as int).toDouble()
          : json['importe_devolucion'].toDouble(),
      productosNoDisponibles: (productosJson as List)
          .map((p) => ProductoNoDisponible.fromJson(
              p is Map<String, dynamic> ? p : Map<String, dynamic>.from(p)))
          .toList(),
      estado: json['estado'],
      referenciaDevolucion: json['referencia_devolucion'],
      fechaSolicitud: DateTime.parse(json['fecha_solicitud']),
      fechaProcesamiento: json['fecha_procesamiento'] != null
          ? DateTime.parse(json['fecha_procesamiento'])
          : null,
      observaciones: json['observaciones'],
    );
  }

  String get estadoTexto {
    switch (estado) {
      case 'pendiente':
        return 'Pendiente';
      case 'procesando':
        return 'Procesando';
      case 'completada':
        return 'Completada';
      case 'fallida':
        return 'Fallida';
      case 'cancelada':
        return 'Cancelada';
      default:
        return 'Desconocido';
    }
  }

  bool get esPendiente => estado == 'pendiente';
  bool get esProcesando => estado == 'procesando';
  bool get esCompletada => estado == 'completada';
  bool get esFallida => estado == 'fallida';
  bool get esCancelada => estado == 'cancelada';
}