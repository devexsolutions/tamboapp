// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'preparacion_estado.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PreparacionEstado _$PreparacionEstadoFromJson(Map<String, dynamic> json) =>
    PreparacionEstado(
      id: (json['id'] as num).toInt(),
      pedidoId: (json['pedidoId'] as num).toInt(),
      productoId: (json['productoId'] as num).toInt(),
      estado: json['estado'] as String,
      comentario: json['comentario'] as String?,
      importeAfectado: (json['importeAfectado'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      sincronizado: json['sincronizado'] as bool? ?? false,
      productoSustitutoId: json['productoSustitutoId'] as String?,
      cantidadDespachada: (json['cantidadDespachada'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$PreparacionEstadoToJson(PreparacionEstado instance) =>
    <String, dynamic>{
      'id': instance.id,
      'pedidoId': instance.pedidoId,
      'productoId': instance.productoId,
      'estado': instance.estado,
      'comentario': instance.comentario,
      'importeAfectado': instance.importeAfectado,
      'timestamp': instance.timestamp.toIso8601String(),
      'sincronizado': instance.sincronizado,
      'productoSustitutoId': instance.productoSustitutoId,
      'cantidadDespachada': instance.cantidadDespachada,
    };

ResumenPreparacion _$ResumenPreparacionFromJson(Map<String, dynamic> json) =>
    ResumenPreparacion(
      pedidoId: (json['pedidoId'] as num).toInt(),
      importeOriginal: (json['importeOriginal'] as num).toDouble(),
      importeNoDisponible: (json['importeNoDisponible'] as num).toDouble(),
      importeFinal: (json['importeFinal'] as num).toDouble(),
      totalProductos: (json['totalProductos'] as num).toInt(),
      productosServidos: (json['productosServidos'] as num).toInt(),
      productosNoDisponibles: (json['productosNoDisponibles'] as num).toInt(),
      productosSustituidos: (json['productosSustituidos'] as num).toInt(),
      productosPendientes: (json['productosPendientes'] as num).toInt(),
      ultimaActualizacion:
          DateTime.parse(json['ultimaActualizacion'] as String),
    );

Map<String, dynamic> _$ResumenPreparacionToJson(ResumenPreparacion instance) =>
    <String, dynamic>{
      'pedidoId': instance.pedidoId,
      'importeOriginal': instance.importeOriginal,
      'importeNoDisponible': instance.importeNoDisponible,
      'importeFinal': instance.importeFinal,
      'totalProductos': instance.totalProductos,
      'productosServidos': instance.productosServidos,
      'productosNoDisponibles': instance.productosNoDisponibles,
      'productosSustituidos': instance.productosSustituidos,
      'productosPendientes': instance.productosPendientes,
      'ultimaActualizacion': instance.ultimaActualizacion.toIso8601String(),
    };
