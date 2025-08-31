import 'package:flutter/material.dart';
import '../models/pedido.dart';
import '../providers/api_pedidos_provider.dart';
import '../theme/app_theme.dart';

/// Utilidades para optimizar el flujo de preparación de pedidos
class PreparacionUtils {
  /// Marca múltiples productos como despachados de una vez
  static Future<bool> marcarMultiplesProductos(
    ApiPedidosProvider provider,
    int pedidoId,
    List<String> productosIds,
    String estado, {
    String? observaciones,
  }) async {
    bool todosExitosos = true;

    for (String productoId in productosIds) {
      final success = await provider.actualizarEstadoProducto(
        pedidoId,
        productoId,
        estado,
        observaciones: observaciones,
        fechaEscaneo: DateTime.now(),
      );
      if (!success) todosExitosos = false;
    }

    return todosExitosos;
  }

  /// Calcula estadísticas de preparación optimizadas
  static Map<String, dynamic> calcularEstadisticasPreparacion(
      List<Producto> productos) {
    final total = productos.length;
    final despachados = productos.where((p) => p.estaDespachado).length;
    final noDisponibles = productos.where((p) => p.noEstaDisponible).length;
    final sustituidos = productos.where((p) => p.estaSustituido).length;
    final pendientes = productos.where((p) => p.estaPendiente).length;

    final procesados = despachados + noDisponibles + sustituidos;
    final progreso = total > 0 ? procesados / total : 0.0;

    return {
      'total': total,
      'despachados': despachados,
      'noDisponibles': noDisponibles,
      'sustituidos': sustituidos,
      'pendientes': pendientes,
      'procesados': procesados,
      'progreso': progreso,
      'completo': procesados == total,
      'parcialmenteServido': procesados == total && noDisponibles > 0,
    };
  }

  /// Obtiene el siguiente producto pendiente de forma inteligente
  static Producto? obtenerSiguienteProducto(
    List<Producto> productos, {
    String? categoriaActual,
    Producto? productoActual,
  }) {
    // Filtrar productos pendientes
    final pendientes = productos.where((p) => p.estaPendiente).toList();
  
    if (pendientes.isEmpty) return null;
  
    // Si hay categoría actual, priorizar productos de la misma categoría padre
    if (categoriaActual != null) {
      final pendientesMismaCategoria = pendientes.where((p) {
        final categoriaPadre = _mapearACategoriaPadre(p.categoriaNombre ?? '');
        return categoriaPadre == categoriaActual;
      }).toList();
  
      if (pendientesMismaCategoria.isNotEmpty) {
        return pendientesMismaCategoria.first;
      }
    }
  
    // Si hay producto actual, buscar el siguiente en la lista
    if (productoActual != null) {
      final indiceActual =
          pendientes.indexWhere((p) => p.id == productoActual.id);
      if (indiceActual >= 0 && indiceActual < pendientes.length - 1) {
        return pendientes[indiceActual + 1];
      }
    }
  
    // Devolver el primer producto pendiente
    return pendientes.first;
  }

  /// Genera sugerencias de productos similares para sustitución
  static List<Producto> obtenerProductosSimilares(
    Producto producto,
    List<Producto> todosLosProductos,
  ) {
    return todosLosProductos
        .where((p) {
          // Misma categoría pero diferente producto
          if (p.id == producto.id) return false;
          if (p.categoria != producto.categoria) return false;

          // Productos disponibles
          if (!p.estaPendiente) return false;

          return true;
        })
        .take(3)
        .toList(); // Máximo 3 sugerencias
  }

  /// Valida si un código de barras coincide con un producto
  /// Obtiene productos por categoría padre
  static List<Producto> obtenerProductosPorCategoria(
      List<Producto> productos, String categoriaPadre) {
    return productos.where((producto) {
      final categoriaProducto = _mapearACategoriaPadre(producto.categoriaNombre ?? '');
      return categoriaProducto == categoriaPadre;
    }).toList();
  }

  /// Mapea categorías específicas a las 4 categorías padre
  static String _mapearACategoriaPadre(String categoriaEspecifica) {
    final categoria = categoriaEspecifica.toLowerCase();
    
    // Mapeo basado en las categorías que aparecen en los productos
    if (categoria.contains('carne') || 
        categoria.contains('pollo') || 
        categoria.contains('pescado') ||
        categoria.contains('carnicería')) {
      return 'CARNICERÍA';
    }
    
    if (categoria.contains('charcutería') || 
        categoria.contains('charcuteria') ||
        categoria.contains('embutido') ||
        categoria.contains('jamón') ||
        categoria.contains('jamon')) {
      return 'CHARCUTERÍA AL CORTE';
    }
    
    if (categoria.contains('fruta') || 
        categoria.contains('verdura') ||
        categoria.contains('frutería') ||
        categoria.contains('fruteria')) {
      return 'FRUTERÍA';
    }
    
    // Todo lo demás va a OTROS
    return 'OTROS';
  }

  static bool validarCodigoBarras(String codigo, Producto producto) {
    // Priorizar el nuevo campo 'ean'
    if (producto.ean != null && producto.ean!.isNotEmpty) {
      return producto.ean == codigo;
    }

    // Fallback al campo anterior
    if (producto.codigoBarras != null && producto.codigoBarras!.isNotEmpty) {
      return producto.codigoBarras == codigo;
    }

    return false;
  }

  /// Muestra feedback visual optimizado
  static void mostrarFeedback(
    BuildContext context,
    String mensaje,
    TipoFeedback tipo, {
    Duration duracion = const Duration(seconds: 2),
  }) {
    Color backgroundColor;
    IconData icono;

    switch (tipo) {
      case TipoFeedback.exito:
        backgroundColor = AppTheme.successColor;
        icono = Icons.check_circle;
        break;
      case TipoFeedback.error:
        backgroundColor = AppTheme.errorColor;
        icono = Icons.error;
        break;
      case TipoFeedback.advertencia:
        backgroundColor = AppTheme.warningColor;
        icono = Icons.warning;
        break;
      case TipoFeedback.info:
        backgroundColor = AppTheme.primaryColor;
        icono = Icons.info;
        break;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icono, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(mensaje)),
          ],
        ),
        backgroundColor: backgroundColor,
        duration: duracion,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  /// Calcula el tiempo estimado de preparación
  static Duration calcularTiempoEstimado(List<Producto> productos) {
    final pendientes = productos.where((p) => p.estaPendiente).length;
    // Estimación: 30 segundos por producto
    return Duration(seconds: pendientes * 30);
  }
}

enum TipoFeedback {
  exito,
  error,
  advertencia,
  info,
}

/// Extensiones para mejorar la experiencia de usuario
extension ProductoExtensions on Producto {
  /// Obtiene el nombre para mostrar de forma optimizada
  String get nombreParaMostrar {
    if (nombre != null && nombre!.isNotEmpty) return nombre!;
    if (detalles.isNotEmpty) return detalles;
    return 'Producto sin nombre';
  }

  /// Obtiene el SKU para mostrar
  String get skuParaMostrar {
    if (sku != null && sku!.isNotEmpty) return sku!;
    if (referencia.isNotEmpty) return referencia;
    return 'Sin SKU';
  }

  /// Determina si el producto necesita atención especial
  bool get necesitaAtencion {
    // Productos con observaciones o características especiales
    return (observaciones != null && observaciones!.isNotEmpty) ||
        (caracteristicas != null && caracteristicas!.isNotEmpty) ||
        (fechaCaducidad != null);
  }

  /// Obtiene el color del estado para la UI
  Color get colorEstado {
    if (estaDespachado) return AppTheme.successColor;
    if (noEstaDisponible) return AppTheme.errorColor;
    if (estaSustituido) return AppTheme.warningColor;
    return AppTheme.primaryColor;
  }
}
