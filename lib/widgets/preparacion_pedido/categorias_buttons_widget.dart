import 'package:flutter/material.dart';
import '../../models/pedido.dart';
import '../../theme/app_theme.dart';

class CategoriasButtonsWidget extends StatelessWidget {
  final Pedido pedido;
  final String? categoriaFiltrada;
  final Function(String?) onCategoriaChanged;

  const CategoriasButtonsWidget({
    Key? key,
    required this.pedido,
    required this.categoriaFiltrada,
    required this.onCategoriaChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Usar productosAgrupados si está disponible, sino agrupar manualmente
    Map<String, List<Producto>> productosPorCategoria;
    
    if (pedido.tieneProductosAgrupados) {
      productosPorCategoria = pedido.productosAgrupados!;
    } else {
      // Fallback: agrupar por las 4 categorías padre usando la categoría ya asignada
      productosPorCategoria = {
        'CARNICERÍA': [],
        'CHARCUTERÍA AL CORTE': [],
        'FRUTERÍA': [],
        'OTROS': [],
      };
      
      for (final producto in pedido.productos) {
        // Usar producto.categoria en lugar de producto.categoriaNombre
        final categoriaPadre = producto.categoria ?? 'OTROS';
        if (productosPorCategoria.containsKey(categoriaPadre)) {
          productosPorCategoria[categoriaPadre]!.add(producto);
        } else {
          productosPorCategoria['OTROS']!.add(producto);
        }
      }
      
      // Eliminar categorías vacías
      productosPorCategoria.removeWhere((key, value) => value.isEmpty);
    }
    
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Categorías de productos',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.0, // Cambiado de 1.2 a 1.0 para más altura
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: productosPorCategoria.length,
            itemBuilder: (context, index) {
              final categoria = productosPorCategoria.keys.elementAt(index);
              final productos = productosPorCategoria[categoria]!;
              // Productos servidos (despachados o sustituidos)
              final servidos = productos
                  .where((p) => p.estaDespachado || p.estaSustituido)
                  .length;

              // Productos no disponibles
              final noDisponibles =
                  productos.where((p) => p.noEstaDisponible).length;

              // Total procesados
              final completados = servidos + noDisponibles;
              final total = productos.length;

              return _buildCategoriaButton(
                  context, categoria, servidos, noDisponibles, total);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriaButton(
      BuildContext context, String categoria, int servidos, int noDisponibles, int total) {
    final procesados = servidos + noDisponibles;
    final isCompleted = procesados == total;
    final isParcialmenteServido = isCompleted && noDisponibles > 0;
    final isSelected = categoriaFiltrada == categoria;
    final progress = total > 0 ? procesados / total : 0.0;
  
    return Container(
      decoration: BoxDecoration(
        color: isSelected
            ? _getCategoriaColor(categoria).withOpacity(0.1)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected
              ? _getCategoriaColor(categoria)
              : isParcialmenteServido
                  ? AppTheme.warningColor
                  : isCompleted
                      ? AppTheme.successColor
                      : Colors.grey[300]!,
          width: isSelected || isCompleted ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            if (categoriaFiltrada == categoria) {
              // Si ya está filtrada esta categoría, quitar filtro
              onCategoriaChanged(null);
            } else {
              // Filtrar por esta categoría
              onCategoriaChanged(categoria);
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Icono centrado
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _getCategoriaColor(categoria).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getCategoriaIcon(categoria),
                    color: _getCategoriaColor(categoria),
                    size: 24,
                  ),
                ),
                const SizedBox(height: 6),
                
                // Nombre de la categoría centrado
                Text(
                  categoria,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                
                // Barra de progreso
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isParcialmenteServido
                        ? AppTheme.warningColor
                        : isCompleted
                            ? AppTheme.successColor
                            : _getCategoriaColor(categoria),
                  ),
                  minHeight: 3,
                ),
                const SizedBox(height: 3),
                
                // Contador centrado
                Text(
                  '$procesados/$total',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isParcialmenteServido
                        ? AppTheme.warningColor
                        : isCompleted
                            ? AppTheme.successColor
                            : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getCategoriaIcon(String categoria) {
    switch (categoria.toUpperCase()) {
      case 'CARNICERÍA':
      case 'CARNICERIA':
        return Icons.restaurant_outlined;
      case 'CHARCUTERÍA':
      case 'CHARCUTERIA':
        return Icons.lunch_dining_outlined;
      case 'FRUTERÍA':
      case 'FRUTERIA':
        return Icons.apple_outlined;
      case 'OTROS':
      default:
        return Icons.shopping_basket_outlined;
    }
  }

  Color _getCategoriaColor(String categoria) {
    switch (categoria.toUpperCase()) {
      case 'CARNICERÍA':
      case 'CARNICERIA':
        return Colors.red;
      case 'CHARCUTERÍA':
      case 'CHARCUTERIA':
        return Colors.orange;
      case 'FRUTERÍA':
      case 'FRUTERIA':
        return Colors.green;
      case 'OTROS':
      default:
        return Colors.grey;
    }
  }

  /// Mapea categorías específicas a las 4 categorías padre
  String _mapearACategoriaPadre(String categoriaEspecifica) {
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
}