import 'package:json_annotation/json_annotation.dart';

part 'preparacion_estado.g.dart';

@JsonSerializable()
class PreparacionEstado {
  final int id;
  final int pedidoId;
  final int productoId;
  final String estado; // 'despachado', 'no_disponible', 'sustituido', 'pendiente'
  final String? comentario;
  final double importeAfectado;
  final DateTime timestamp;
  final bool sincronizado;
  final String? productoSustitutoId;
  final double? cantidadDespachada;

  const PreparacionEstado({
    required this.id,
    required this.pedidoId,
    required this.productoId,
    required this.estado,
    this.comentario,
    required this.importeAfectado,
    required this.timestamp,
    this.sincronizado = false,
    this.productoSustitutoId,
    this.cantidadDespachada,
  });

  factory PreparacionEstado.fromJson(Map<String, dynamic> json) =>
      _$PreparacionEstadoFromJson(json);

  Map<String, dynamic> toJson() => _$PreparacionEstadoToJson(this);

  PreparacionEstado copyWith({
    int? id,
    int? pedidoId,
    int? productoId,
    String? estado,
    String? comentario,
    double? importeAfectado,
    DateTime? timestamp,
    bool? sincronizado,
    String? productoSustitutoId,
    double? cantidadDespachada,
  }) {
    return PreparacionEstado(
      id: id ?? this.id,
      pedidoId: pedidoId ?? this.pedidoId,
      productoId: productoId ?? this.productoId,
      estado: estado ?? this.estado,
      comentario: comentario ?? this.comentario,
      importeAfectado: importeAfectado ?? this.importeAfectado,
      timestamp: timestamp ?? this.timestamp,
      sincronizado: sincronizado ?? this.sincronizado,
      productoSustitutoId: productoSustitutoId ?? this.productoSustitutoId,
      cantidadDespachada: cantidadDespachada ?? this.cantidadDespachada,
    );
  }

  // Métodos de utilidad
  bool get esNoDisponible => estado == 'no_disponible';
  bool get esDespachado => estado == 'despachado';
  bool get esSustituido => estado == 'sustituido';
  bool get estaPendiente => estado == 'pendiente';
}

@JsonSerializable()
class ResumenPreparacion {
  final int pedidoId;
  final double importeOriginal;
  final double importeNoDisponible;
  final double importeFinal;
  final int totalProductos;
  final int productosServidos;
  final int productosNoDisponibles;
  final int productosSustituidos;
  final int productosPendientes;
  final DateTime ultimaActualizacion;

  const ResumenPreparacion({
    required this.pedidoId,
    required this.importeOriginal,
    required this.importeNoDisponible,
    required this.importeFinal,
    required this.totalProductos,
    required this.productosServidos,
    required this.productosNoDisponibles,
    required this.productosSustituidos,
    required this.productosPendientes,
    required this.ultimaActualizacion,
  });

  factory ResumenPreparacion.fromJson(Map<String, dynamic> json) =>
      _$ResumenPreparacionFromJson(json);

  Map<String, dynamic> toJson() => _$ResumenPreparacionToJson(this);

  double get porcentajeCompletado {
    if (totalProductos == 0) return 0.0;
    final procesados = productosServidos + productosNoDisponibles + productosSustituidos;
    return procesados / totalProductos;
  }

  bool get estaCompleto => productosPendientes == 0;
}