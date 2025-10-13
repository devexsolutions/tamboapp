import 'package:json_annotation/json_annotation.dart';

part 'pedido.g.dart';

// Helper function para convertir int a String
String? _intToString(dynamic value) {
  if (value == null) return null;
  if (value is String) return value;
  if (value is int) return value.toString();
  return value.toString();
}

// Conversor no nulo: siempre devuelve String
String _toStringNonNull(dynamic value) {
  if (value == null) return '';
  if (value is String) return value;
  if (value is int) return value.toString();
  return value.toString();
}

@JsonSerializable()
class Pedido {
  final int id;
  final int? idEnvio;
  final String cliente;
  final String estado;
  final String? estadoDesc;
  final String tipoEntrega;
  final double total;
  final String metodoPago;
  final String? observaciones;
  final String? franja;
  final List<Producto> productos;

  // Nuevo campo para productos agrupados por categorías
  @JsonKey(includeIfNull: false)
  final Map<String, List<Producto>>? productosAgrupados;

  final ResumenPedido resumen;

  // Campos adicionales para compatibilidad
  @JsonKey(includeIfNull: false)
  final DateTime? fechaPedido;
  @JsonKey(includeIfNull: false)
  final DateTime? fechaEntregaEstimada;
  final String? franjaHoraria;
  final Cliente? clienteObj;
  final String? observacionesGenerales;
  final String? estadoPago;
  final String? repartidor;
  final String? vehiculo;
  final String? codigoRecogida;
  final String? tiempoEstimadoLlegada;
  final String? observacionesBultos;

  Pedido(
      {required this.id,
      this.idEnvio,
      required this.cliente,
      required this.estado,
      this.estadoDesc,
      required this.tipoEntrega,
      required this.total,
      required this.metodoPago,
      this.observaciones,
      this.franja,
      required this.productos,
      this.productosAgrupados,
      required this.resumen,
      this.fechaPedido,
      this.fechaEntregaEstimada,
      this.franjaHoraria,
      this.clienteObj,
      this.observacionesGenerales,
      this.estadoPago,
      this.repartidor,
      this.vehiculo,
      this.codigoRecogida,
      this.tiempoEstimadoLlegada,
      this.observacionesBultos});

  factory Pedido.fromJson(Map<String, dynamic> json) => _$PedidoFromJson(json);
  Map<String, dynamic> toJson() => _$PedidoToJson(this);

  // Método para obtener productos por categoría
  List<Producto> getProductosPorCategoria(String categoria) {
    if (productosAgrupados != null) {
      return productosAgrupados![categoria] ?? [];
    }
    return productos;
  }

  // Método para obtener todas las categorías disponibles
  List<String> get categoriasDisponibles {
    if (productosAgrupados != null) {
      return productosAgrupados!.keys.toList();
    }
    return ['TODOS'];
  }

  // Método para verificar si tiene productos agrupados
  bool get tieneProductosAgrupados => productosAgrupados != null;

  // Método para obtener el color del estado
  String get estadoColor {
    switch (estado.toLowerCase()) {
      case 'preparando':
        return '#FF9800';
      case 'listo_recogida':
        return '#4CAF50';
      case 'en_reparto':
        return '#2196F3';
      case 'entregado':
        return '#8BC34A';
      case 'cancelado':
        return '#F44336';
      default:
        return '#9E9E9E';
    }
  }

  // Método para obtener el texto del estado
  String get estadoTexto {
    switch (estado.toLowerCase()) {
      case 'preparando':
        return 'Preparando';
      case 'listo_recogida':
        return 'Listo para recogida';
      case 'en_reparto':
        return 'En reparto';
      case 'entregado':
        return 'Entregado';
      case 'cancelado':
        return 'Cancelado';
      default:
        return estado;
    }
  }

  // Método para obtener el texto del tipo de entrega
  String get tipoEntregaTexto {
    switch (tipoEntrega.toLowerCase()) {
      case 'domicilio':
        return 'Entrega a domicilio';
      case 'recogida_tienda':
        return 'Recogida en tienda';
      case 'domicilio_express':
        return 'Entrega express';
      default:
        return tipoEntrega;
    }
  }
}

@JsonSerializable()
class Cliente {
  @JsonKey(fromJson: _toStringNonNull)
  final String id;
  final String nombre;
  final String email;
  @JsonKey(fromJson: _toStringNonNull)
  final String telefono;
  final DireccionEntrega? direccionEntrega;
  final Tienda? tienda;

  Cliente({
    required this.id,
    required this.nombre,
    required this.email,
    required this.telefono,
    this.direccionEntrega,
    this.tienda,
  });

  factory Cliente.fromJson(Map<String, dynamic> json) =>
      _$ClienteFromJson(json);
  Map<String, dynamic> toJson() => _$ClienteToJson(this);
}

@JsonSerializable()
class DireccionEntrega {
  final String calle;
  final String ciudad;
  @JsonKey(fromJson: _toStringNonNull)
  final String codigoPostal;
  final String provincia;
  final String pais;
  final String? instrucciones;

  DireccionEntrega({
    required this.calle,
    required this.ciudad,
    required this.codigoPostal,
    required this.provincia,
    required this.pais,
    this.instrucciones,
  });

  factory DireccionEntrega.fromJson(Map<String, dynamic> json) =>
      _$DireccionEntregaFromJson(json);
  Map<String, dynamic> toJson() => _$DireccionEntregaToJson(this);

  String get direccionCompleta {
    return '$calle, $ciudad, $codigoPostal, $provincia';
  }
}

@JsonSerializable()
class Tienda {
  final String codigo;
  final String nombre;
  final String direccion;

  Tienda({
    required this.codigo,
    required this.nombre,
    required this.direccion,
  });

  factory Tienda.fromJson(Map<String, dynamic> json) => _$TiendaFromJson(json);
  Map<String, dynamic> toJson() => _$TiendaToJson(this);
}

@JsonSerializable()
class Producto {
  final int id;
  final int idPedido;
  final int idProducto;
  final String detalles;
  final double cantidad;
  final double precioUnidad;
  final double iva;
  final double subtotal;
  final int accionCompra;
  final String? servido;
  final String referencia;
  final String textoWeb;
  final int idTambo;

  // Nuevos campos del JSON
  final String? ean;
  final int? categoriaTamboId;
  final String? categoriaNombre;
  final String? categoriaDescripcion;

  // Campos adicionales para compatibilidad
  final String? nombre;
  final String? sku;
  final String? categoria;
  final String? subcategoria;
  final String? marca;
  final String? unidadMedida;
  final double? precioUnitario;
  final String? fechaCaducidad;
  final String? observaciones;
  final Map<String, dynamic>? caracteristicas;

  // Campos para el proceso de preparación
  final String? estadoPreparacion;
  final String? codigoBarras;
  @JsonKey(name: 'producto_sustituto_id', fromJson: _intToString)
  final String? productoSustitutoId;
  @JsonKey(name: 'producto_sustituto_nombre')
  final String? productoSustitutoNombre;
  @JsonKey(name: 'producto_sustituto_sku')
  final String? productoSustitutoSku;
  @JsonKey(name: 'producto_sustituto_precio', fromJson: _intToString)
  final String? productoSustitutoPrecio;
  @JsonKey(name: 'producto_sustituto_cantidad', fromJson: _intToString)
  final String? productoSustitutoCantidad;
  final String? observacionesPreparacion;
  final DateTime? fechaEscaneo;

  Producto({
    required this.id,
    required this.idPedido,
    required this.idProducto,
    required this.detalles,
    required this.cantidad,
    required this.precioUnidad,
    required this.iva,
    required this.subtotal,
    required this.accionCompra,
    this.servido,
    required this.referencia,
    required this.textoWeb,
    required this.idTambo,
    // Nuevos campos
    this.ean,
    this.categoriaTamboId,
    this.categoriaNombre,
    this.categoriaDescripcion,
    this.nombre,
    this.sku,
    this.categoria,
    this.subcategoria,
    this.marca,
    this.unidadMedida,
    this.precioUnitario,
    this.fechaCaducidad,
    this.observaciones,
    this.caracteristicas,
    this.estadoPreparacion,
    this.codigoBarras,
    this.productoSustitutoId,
    this.productoSustitutoNombre,
    this.productoSustitutoSku,
    this.productoSustitutoPrecio,
    this.productoSustitutoCantidad,
    this.observacionesPreparacion,
    this.fechaEscaneo,
  });

  factory Producto.fromJson(Map<String, dynamic> json) =>
      _$ProductoFromJson(json);
  Map<String, dynamic> toJson() => _$ProductoToJson(this);

  String get cantidadTexto {
    if (cantidad == cantidad.toInt()) {
      return '${cantidad.toInt()} $unidadMedida';
    }
    return '$cantidad $unidadMedida';
  }

  // Método para crear una copia con cambios
  Producto copyWith({
    int? id,
    int? idPedido,
    int? idProducto,
    String? detalles,
    double? cantidad,
    double? precioUnidad,
    double? iva,
    double? subtotal,
    int? accionCompra,
    String? servido,
    String? referencia,
    String? textoWeb,
    int? idTambo,
    String? nombre,
    String? sku,
    String? categoria,
    String? subcategoria,
    String? marca,
    String? unidadMedida,
    double? precioUnitario,
    String? fechaCaducidad,
    String? observaciones,
    Map<String, dynamic>? caracteristicas,
    String? estadoPreparacion,
    String? codigoBarras,
    String? productoSustitutoId,
    String? productoSustitutoNombre,
    String? productoSustitutoSku,
    String? productoSustitutoPrecio,
    String? observacionesPreparacion,
    DateTime? fechaEscaneo,
  }) {
    return Producto(
      id: id ?? this.id,
      idPedido: idPedido ?? this.idPedido,
      idProducto: idProducto ?? this.idProducto,
      detalles: detalles ?? this.detalles,
      cantidad: cantidad ?? this.cantidad,
      precioUnidad: precioUnidad ?? this.precioUnidad,
      iva: iva ?? this.iva,
      subtotal: subtotal ?? this.subtotal,
      accionCompra: accionCompra ?? this.accionCompra,
      servido: servido ?? this.servido,
      referencia: referencia ?? this.referencia,
      textoWeb: textoWeb ?? this.textoWeb,
      idTambo: idTambo ?? this.idTambo,
      nombre: nombre ?? this.nombre,
      sku: sku ?? this.sku,
      categoria: categoria ?? this.categoria,
      subcategoria: subcategoria ?? this.subcategoria,
      marca: marca ?? this.marca,
      unidadMedida: unidadMedida ?? this.unidadMedida,
      precioUnitario: precioUnitario ?? this.precioUnitario,
      fechaCaducidad: fechaCaducidad ?? this.fechaCaducidad,
      observaciones: observaciones ?? this.observaciones,
      caracteristicas: caracteristicas ?? this.caracteristicas,
      estadoPreparacion: estadoPreparacion ?? this.estadoPreparacion,
      codigoBarras: codigoBarras ?? this.codigoBarras,
      productoSustitutoId: productoSustitutoId ?? this.productoSustitutoId,
      productoSustitutoNombre:
          productoSustitutoNombre ?? this.productoSustitutoNombre,
      productoSustitutoSku: productoSustitutoSku ?? this.productoSustitutoSku,
      observacionesPreparacion:
          observacionesPreparacion ?? this.observacionesPreparacion,
      fechaEscaneo: fechaEscaneo ?? this.fechaEscaneo,
    );
  }

  // Getters para el estado
  bool get estaPendiente => estadoPreparacion == 'pendiente';
  bool get estaDespachado => estadoPreparacion == 'despachado';
  bool get estaSustituido => estadoPreparacion == 'sustituido';
  bool get noEstaDisponible => estadoPreparacion == 'no_disponible';
}

@JsonSerializable()
class ResumenPedido {
  final double subtotal;
  final int totalProductos;
  final int totalItems;
  final double descuentos;
  final double impuestos;
  final double gastosEnvio;
  final double total;

  // Campos adicionales para compatibilidad
  final double? subtotalProductos;
  final double? iva;
  final double? gastoEnvio;
  final double? gastoEnvioExpress;
  final double? descuentoFidelizacion;
  final String? moneda;

  ResumenPedido({
    required this.subtotal,
    required this.totalProductos,
    required this.totalItems,
    required this.descuentos,
    required this.impuestos,
    required this.gastosEnvio,
    required this.total,
    this.subtotalProductos,
    this.iva,
    this.gastoEnvio,
    this.gastoEnvioExpress,
    this.descuentoFidelizacion,
    this.moneda,
  });

  factory ResumenPedido.fromJson(Map<String, dynamic> json) =>
      _$ResumenPedidoFromJson(json);
  Map<String, dynamic> toJson() => _$ResumenPedidoToJson(this);

  double get gastoEnvioTotal {
    return (gastoEnvio ?? 0.0) + (gastoEnvioExpress ?? 0.0);
  }
}

@JsonSerializable()
class PedidosResponse {
  final List<Pedido> pedidos;
  final Metadatos metadatos;

  PedidosResponse({
    required this.pedidos,
    required this.metadatos,
  });

  factory PedidosResponse.fromJson(Map<String, dynamic> json) =>
      _$PedidosResponseFromJson(json);
  Map<String, dynamic> toJson() => _$PedidosResponseToJson(this);
}

@JsonSerializable()
class Metadatos {
  final int totalPedidos;
  final DateTime fechaConsulta;
  final String version;
  final FiltrosAplicados filtrosAplicados;
  final List<String> categorias;

  Metadatos({
    required this.totalPedidos,
    required this.fechaConsulta,
    required this.version,
    required this.filtrosAplicados,
    required this.categorias,
  });

  factory Metadatos.fromJson(Map<String, dynamic> json) =>
      _$MetadatosFromJson(json);
  Map<String, dynamic> toJson() => _$MetadatosToJson(this);
}

@JsonSerializable()
class FiltrosAplicados {
  final String fechaDesde;
  final String fechaHasta;
  final List<String> tiposEntrega;

  FiltrosAplicados({
    required this.fechaDesde,
    required this.fechaHasta,
    required this.tiposEntrega,
  });

  factory FiltrosAplicados.fromJson(Map<String, dynamic> json) =>
      _$FiltrosAplicadosFromJson(json);
  Map<String, dynamic> toJson() => _$FiltrosAplicadosToJson(this);
}
