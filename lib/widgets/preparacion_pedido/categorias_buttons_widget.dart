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
    // Agrupar productos por categoría
    final Map<String, List<Producto>> productosPorCategoria = {};
    for (final producto in pedido.productos) {
      final categoria = producto.categoria ?? 'Sin categoría';
      if (!productosPorCategoria.containsKey(categoria)) {
        productosPorCategoria[categoria] = [];
      }
      productosPorCategoria[categoria]!.add(producto);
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
              childAspectRatio: 2.5,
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
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    // Icono de la categoría
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _getCategoriaColor(categoria).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        _getCategoriaIcon(categoria),
                        color: _getCategoriaColor(categoria),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Nombre de la categoría
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            categoria,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          // Barra de progreso mini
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
                        ],
                      ),
                    ),
                    // Contador
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isParcialmenteServido
                            ? AppTheme.warningColor
                            : isCompleted
                                ? AppTheme.successColor
                                : Colors.grey[400],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$procesados/$total',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getCategoriaIcon(String categoria) {
    switch (categoria.toLowerCase()) {
      case 'lácteos y huevos':
        return Icons.egg_outlined;
      case 'frutas y verduras':
        return Icons.apple_outlined;
      case 'carnes y pescados':
        return Icons.restaurant_outlined;
      case 'panadería y bollería':
        return Icons.bakery_dining_outlined;
      case 'bebidas':
        return Icons.local_drink_outlined;
      case 'alimentación seca':
        return Icons.grain_outlined;
      case 'conservas':
        return Icons.inventory_2_outlined;
      case 'aceites y vinagres':
        return Icons.water_drop_outlined;
      case 'limpieza':
        return Icons.cleaning_services_outlined;
      case 'higiene':
        return Icons.soap_outlined;
      default:
        return Icons.shopping_basket_outlined;
    }
  }

  Color _getCategoriaColor(String categoria) {
    switch (categoria.toLowerCase()) {
      case 'lácteos y huevos':
        return Colors.blue;
      case 'frutas y verduras':
        return Colors.green;
      case 'carnes y pescados':
        return Colors.red;
      case 'panadería y bollería':
        return Colors.orange;
      case 'bebidas':
        return Colors.cyan;
      case 'alimentación seca':
        return Colors.brown;
      case 'conservas':
        return Colors.purple;
      case 'aceites y vinagres':
        return Colors.amber;
      case 'limpieza':
        return Colors.teal;
      case 'higiene':
        return Colors.pink;
      default:
        return Colors.grey;
    }
  }
}