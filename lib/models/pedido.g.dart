// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pedido.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Pedido _$PedidoFromJson(Map<String, dynamic> json) => Pedido(
      id: (json['id'] as num).toInt(),
      idEnvio: (json['idEnvio'] as num?)?.toInt(),
      cliente: json['cliente'] as String,
      estado: json['estado'] as String,
      estadoDesc: json['estadoDesc'] as String?,
      tipoEntrega: json['tipoEntrega'] as String,
      total: (json['total'] as num).toDouble(),
      metodoPago: json['metodoPago'] as String,
      observaciones: json['observaciones'] as String?,
      franja: json['franja'] as String?,
      productos: (json['productos'] as List<dynamic>)
          .map((e) => Producto.fromJson(e as Map<String, dynamic>))
          .toList(),
      productosAgrupados:
          (json['productosAgrupados'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(
            k,
            (e as List<dynamic>)
                .map((e) => Producto.fromJson(e as Map<String, dynamic>))
                .toList()),
      ),
      resumen: ResumenPedido.fromJson(json['resumen'] as Map<String, dynamic>),
      fechaPedido: json['fechaPedido'] == null
          ? null
          : DateTime.parse(json['fechaPedido'] as String),
      fechaEntregaEstimada: json['fechaEntregaEstimada'] == null
          ? null
          : DateTime.parse(json['fechaEntregaEstimada'] as String),
      franjaHoraria: json['franjaHoraria'] as String?,
      clienteObj: json['clienteObj'] == null
          ? null
          : Cliente.fromJson(json['clienteObj'] as Map<String, dynamic>),
      observacionesGenerales: json['observacionesGenerales'] as String?,
      estadoPago: json['estadoPago'] as String?,
      repartidor: json['repartidor'] as String?,
      vehiculo: json['vehiculo'] as String?,
      codigoRecogida: json['codigoRecogida'] as String?,
      tiempoEstimadoLlegada: json['tiempoEstimadoLlegada'] as String?,
      observacionesBultos: json['observacionesBultos'] as String?,
    );

Map<String, dynamic> _$PedidoToJson(Pedido instance) {
  final val = <String, dynamic>{
    'id': instance.id,
    'idEnvio': instance.idEnvio,
    'cliente': instance.cliente,
    'estado': instance.estado,
    'estadoDesc': instance.estadoDesc,
    'tipoEntrega': instance.tipoEntrega,
    'total': instance.total,
    'metodoPago': instance.metodoPago,
    'observaciones': instance.observaciones,
    'franja': instance.franja,
    'productos': instance.productos,
  };

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('productosAgrupados', instance.productosAgrupados);
  val['resumen'] = instance.resumen;
  writeNotNull('fechaPedido', instance.fechaPedido?.toIso8601String());
  writeNotNull(
      'fechaEntregaEstimada', instance.fechaEntregaEstimada?.toIso8601String());
  val['franjaHoraria'] = instance.franjaHoraria;
  val['clienteObj'] = instance.clienteObj;
  val['observacionesGenerales'] = instance.observacionesGenerales;
  val['estadoPago'] = instance.estadoPago;
  val['repartidor'] = instance.repartidor;
  val['vehiculo'] = instance.vehiculo;
  val['codigoRecogida'] = instance.codigoRecogida;
  val['tiempoEstimadoLlegada'] = instance.tiempoEstimadoLlegada;
  val['observacionesBultos'] = instance.observacionesBultos;
  return val;
}

Cliente _$ClienteFromJson(Map<String, dynamic> json) => Cliente(
      id: _toStringNonNull(json['id']),
      nombre: json['nombre'] as String,
      email: json['email'] as String,
      telefono: _toStringNonNull(json['telefono']),
      direccionEntrega: json['direccionEntrega'] == null
          ? null
          : DireccionEntrega.fromJson(
              json['direccionEntrega'] as Map<String, dynamic>),
      tienda: json['tienda'] == null
          ? null
          : Tienda.fromJson(json['tienda'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ClienteToJson(Cliente instance) => <String, dynamic>{
      'id': instance.id,
      'nombre': instance.nombre,
      'email': instance.email,
      'telefono': instance.telefono,
      'direccionEntrega': instance.direccionEntrega,
      'tienda': instance.tienda,
    };

DireccionEntrega _$DireccionEntregaFromJson(Map<String, dynamic> json) =>
    DireccionEntrega(
      calle: json['calle'] as String,
      ciudad: json['ciudad'] as String,
      codigoPostal: _toStringNonNull(json['codigoPostal']),
      provincia: json['provincia'] as String,
      pais: json['pais'] as String,
      instrucciones: json['instrucciones'] as String?,
    );

Map<String, dynamic> _$DireccionEntregaToJson(DireccionEntrega instance) =>
    <String, dynamic>{
      'calle': instance.calle,
      'ciudad': instance.ciudad,
      'codigoPostal': instance.codigoPostal,
      'provincia': instance.provincia,
      'pais': instance.pais,
      'instrucciones': instance.instrucciones,
    };

Tienda _$TiendaFromJson(Map<String, dynamic> json) => Tienda(
      codigo: json['codigo'] as String,
      nombre: json['nombre'] as String,
      direccion: json['direccion'] as String,
    );

Map<String, dynamic> _$TiendaToJson(Tienda instance) => <String, dynamic>{
      'codigo': instance.codigo,
      'nombre': instance.nombre,
      'direccion': instance.direccion,
    };

Producto _$ProductoFromJson(Map<String, dynamic> json) => Producto(
      id: (json['id'] as num).toInt(),
      idPedido: (json['idPedido'] as num).toInt(),
      idProducto: (json['idProducto'] as num).toInt(),
      detalles: json['detalles'] as String,
      cantidad: (json['cantidad'] as num).toDouble(),
      precioUnidad: (json['precioUnidad'] as num).toDouble(),
      iva: (json['iva'] as num).toDouble(),
      subtotal: (json['subtotal'] as num).toDouble(),
      accionCompra: (json['accionCompra'] as num).toInt(),
      servido: json['servido'] as String?,
      referencia: json['referencia'] as String,
      textoWeb: json['textoWeb'] as String,
      idTambo: (json['idTambo'] as num).toInt(),
      ean: json['ean'] as String?,
      categoriaTamboId: (json['categoriaTamboId'] as num?)?.toInt(),
      categoriaNombre: json['categoriaNombre'] as String?,
      categoriaDescripcion: json['categoriaDescripcion'] as String?,
      nombre: json['nombre'] as String?,
      sku: json['sku'] as String?,
      categoria: json['categoria'] as String?,
      subcategoria: json['subcategoria'] as String?,
      marca: json['marca'] as String?,
      unidadMedida: json['unidadMedida'] as String?,
      precioUnitario: (json['precioUnitario'] as num?)?.toDouble(),
      fechaCaducidad: json['fechaCaducidad'] as String?,
      observaciones: json['observaciones'] as String?,
      caracteristicas: json['caracteristicas'] as Map<String, dynamic>?,
      estadoPreparacion: json['estadoPreparacion'] as String?,
      codigoBarras: json['codigoBarras'] as String?,
      productoSustitutoId: _intToString(json['producto_sustituto_id']),
      productoSustitutoNombre: json['producto_sustituto_nombre'] as String?,
      productoSustitutoSku: json['producto_sustituto_sku'] as String?,
      productoSustitutoPrecio: _intToString(json['producto_sustituto_precio']),
      productoSustitutoCantidad:
          _intToString(json['producto_sustituto_cantidad']),
      observacionesPreparacion: json['observacionesPreparacion'] as String?,
      fechaEscaneo: json['fechaEscaneo'] == null
          ? null
          : DateTime.parse(json['fechaEscaneo'] as String),
    );

Map<String, dynamic> _$ProductoToJson(Producto instance) => <String, dynamic>{
      'id': instance.id,
      'idPedido': instance.idPedido,
      'idProducto': instance.idProducto,
      'detalles': instance.detalles,
      'cantidad': instance.cantidad,
      'precioUnidad': instance.precioUnidad,
      'iva': instance.iva,
      'subtotal': instance.subtotal,
      'accionCompra': instance.accionCompra,
      'servido': instance.servido,
      'referencia': instance.referencia,
      'textoWeb': instance.textoWeb,
      'idTambo': instance.idTambo,
      'ean': instance.ean,
      'categoriaTamboId': instance.categoriaTamboId,
      'categoriaNombre': instance.categoriaNombre,
      'categoriaDescripcion': instance.categoriaDescripcion,
      'nombre': instance.nombre,
      'sku': instance.sku,
      'categoria': instance.categoria,
      'subcategoria': instance.subcategoria,
      'marca': instance.marca,
      'unidadMedida': instance.unidadMedida,
      'precioUnitario': instance.precioUnitario,
      'fechaCaducidad': instance.fechaCaducidad,
      'observaciones': instance.observaciones,
      'caracteristicas': instance.caracteristicas,
      'estadoPreparacion': instance.estadoPreparacion,
      'codigoBarras': instance.codigoBarras,
      'producto_sustituto_id': instance.productoSustitutoId,
      'producto_sustituto_nombre': instance.productoSustitutoNombre,
      'producto_sustituto_sku': instance.productoSustitutoSku,
      'producto_sustituto_precio': instance.productoSustitutoPrecio,
      'producto_sustituto_cantidad': instance.productoSustitutoCantidad,
      'observacionesPreparacion': instance.observacionesPreparacion,
      'fechaEscaneo': instance.fechaEscaneo?.toIso8601String(),
    };

ResumenPedido _$ResumenPedidoFromJson(Map<String, dynamic> json) =>
    ResumenPedido(
      subtotal: (json['subtotal'] as num).toDouble(),
      totalProductos: (json['totalProductos'] as num).toInt(),
      totalItems: (json['totalItems'] as num).toInt(),
      descuentos: (json['descuentos'] as num).toDouble(),
      impuestos: (json['impuestos'] as num).toDouble(),
      gastosEnvio: (json['gastosEnvio'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      subtotalProductos: (json['subtotalProductos'] as num?)?.toDouble(),
      iva: (json['iva'] as num?)?.toDouble(),
      gastoEnvio: (json['gastoEnvio'] as num?)?.toDouble(),
      gastoEnvioExpress: (json['gastoEnvioExpress'] as num?)?.toDouble(),
      descuentoFidelizacion:
          (json['descuentoFidelizacion'] as num?)?.toDouble(),
      moneda: json['moneda'] as String?,
    );

Map<String, dynamic> _$ResumenPedidoToJson(ResumenPedido instance) =>
    <String, dynamic>{
      'subtotal': instance.subtotal,
      'totalProductos': instance.totalProductos,
      'totalItems': instance.totalItems,
      'descuentos': instance.descuentos,
      'impuestos': instance.impuestos,
      'gastosEnvio': instance.gastosEnvio,
      'total': instance.total,
      'subtotalProductos': instance.subtotalProductos,
      'iva': instance.iva,
      'gastoEnvio': instance.gastoEnvio,
      'gastoEnvioExpress': instance.gastoEnvioExpress,
      'descuentoFidelizacion': instance.descuentoFidelizacion,
      'moneda': instance.moneda,
    };

PedidosResponse _$PedidosResponseFromJson(Map<String, dynamic> json) =>
    PedidosResponse(
      pedidos: (json['pedidos'] as List<dynamic>)
          .map((e) => Pedido.fromJson(e as Map<String, dynamic>))
          .toList(),
      metadatos: Metadatos.fromJson(json['metadatos'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PedidosResponseToJson(PedidosResponse instance) =>
    <String, dynamic>{
      'pedidos': instance.pedidos,
      'metadatos': instance.metadatos,
    };

Metadatos _$MetadatosFromJson(Map<String, dynamic> json) => Metadatos(
      totalPedidos: (json['totalPedidos'] as num).toInt(),
      fechaConsulta: DateTime.parse(json['fechaConsulta'] as String),
      version: json['version'] as String,
      filtrosAplicados: FiltrosAplicados.fromJson(
          json['filtrosAplicados'] as Map<String, dynamic>),
      categorias: (json['categorias'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$MetadatosToJson(Metadatos instance) => <String, dynamic>{
      'totalPedidos': instance.totalPedidos,
      'fechaConsulta': instance.fechaConsulta.toIso8601String(),
      'version': instance.version,
      'filtrosAplicados': instance.filtrosAplicados,
      'categorias': instance.categorias,
    };

FiltrosAplicados _$FiltrosAplicadosFromJson(Map<String, dynamic> json) =>
    FiltrosAplicados(
      fechaDesde: json['fechaDesde'] as String,
      fechaHasta: json['fechaHasta'] as String,
      tiposEntrega: (json['tiposEntrega'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$FiltrosAplicadosToJson(FiltrosAplicados instance) =>
    <String, dynamic>{
      'fechaDesde': instance.fechaDesde,
      'fechaHasta': instance.fechaHasta,
      'tiposEntrega': instance.tiposEntrega,
    };
