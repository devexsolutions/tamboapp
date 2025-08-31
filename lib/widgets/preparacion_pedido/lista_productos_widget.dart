import 'package:flutter/material.dart';
import '../../models/pedido.dart';
import '../../providers/api_pedidos_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/preparacion_utils.dart';
import '../../utils/permissions_helper.dart';
import '../navegacion_inteligente_widget.dart';
import '../marcado_rapido_widget.dart';
import '../producto_preparacion_card.dart';

class ListaProductosWidget extends StatefulWidget {
  final Pedido pedido;
  final ApiPedidosProvider provider;
  final String? categoriaFiltrada;
  final Producto? productoActual;
  final bool modoOptimizado;
  final Map<String, dynamic> estadosPreparacion;
  final PageController pageController;
  final Function(String, dynamic, {double? cantidadNoDisponible}) onGuardarEstadoProducto;
  final Function(String?) onProductoSeleccionadoChanged;
  final Function(bool) onMostrarEscanerChanged;
  final Function(BuildContext, ApiPedidosProvider, Pedido, Producto) onMostrarDialogoSustitucion;
  final Function(Producto) onProductoActualChanged;

  const ListaProductosWidget({
    Key? key,
    required this.pedido,
    required this.provider,
    required this.categoriaFiltrada,
    required this.productoActual,
    required this.modoOptimizado,
    required this.estadosPreparacion,
    required this.pageController,
    required this.onGuardarEstadoProducto,
    required this.onProductoSeleccionadoChanged,
    required this.onMostrarEscanerChanged,
    required this.onMostrarDialogoSustitucion,
    required this.onProductoActualChanged,
  }) : super(key: key);

  @override
  State<ListaProductosWidget> createState() => _ListaProductosWidgetState();
}

class _ListaProductosWidgetState extends State<ListaProductosWidget> {
  void _scrollToProduct(Producto producto) {
    widget.onProductoActualChanged(producto);
  }

  // Método corregido para obtener productos filtrados
  List<Producto> _obtenerProductosFiltrados() {
    if (widget.categoriaFiltrada == null) {
      return widget.pedido.productos;
    }
    
    // Usar el nuevo método del modelo Pedido
    if (widget.pedido.tieneProductosAgrupados) {
      return widget.pedido.getProductosPorCategoria(widget.categoriaFiltrada!);
    }
    
    // Fallback: filtrar usando el mapeo a categorías padre
    return widget.pedido.productos.where((producto) {
      final categoriaPadre = _mapearACategoriaPadre(producto.categoriaNombre ?? '');
      return categoriaPadre == widget.categoriaFiltrada;
    }).toList();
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

  @override
  Widget build(BuildContext context) {
    // Usar el método corregido para filtrar productos
    final productosFiltrados = _obtenerProductosFiltrados();

    // Calcular estadísticas optimizadas
    final estadisticas =
        PreparacionUtils.calcularEstadisticasPreparacion(widget.pedido.productos);

    return Column(
      children: [
        // Widget de navegación inteligente
        if (widget.modoOptimizado)
          NavegacionInteligenteWidget(
            pedido: widget.pedido,
            categoriaActual: widget.categoriaFiltrada,
            onCategoriaSeleccionada: (categoria) {
              // This will be handled by parent widget
            },
            onProductoSeleccionado: (producto) {
              widget.onProductoActualChanged(producto);
              // Scroll al producto seleccionado
              _scrollToProduct(producto);
            },
            onMostrarTodos: () {
              // This will be handled by parent widget
            },
          ),

        // Widget de marcado rápido
        if (widget.modoOptimizado && productosFiltrados.isNotEmpty)
          MarcadoRapidoWidget(
            pedido: widget.pedido,
            provider: widget.provider,
            onProductoSeleccionado: (producto) {
              widget.onProductoActualChanged(producto);
              _scrollToProduct(producto);
            },
          ),

        // Mostrar filtro activo si existe (modo clásico)
        if (!widget.modoOptimizado && widget.categoriaFiltrada != null)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _getCategoriaColor(widget.categoriaFiltrada!).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border:
                  Border.all(color: _getCategoriaColor(widget.categoriaFiltrada!)),
            ),
            child: Row(
              children: [
                Icon(
                  _getCategoriaIcon(widget.categoriaFiltrada!),
                  color: _getCategoriaColor(widget.categoriaFiltrada!),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Mostrando: ${widget.categoriaFiltrada}',
                    style: TextStyle(
                      color: _getCategoriaColor(widget.categoriaFiltrada!),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // This will be handled by parent widget
                  },
                  child: const Text('Mostrar todos'),
                ),
              ],
            ),
          ),

        // Lista de productos optimizada
        Expanded(
          child: ListView.builder(
            controller: widget.pageController,
            padding: const EdgeInsets.all(16),
            itemCount: productosFiltrados.length,
            itemBuilder: (context, index) {
              final producto = productosFiltrados[index];
              final isSelected = widget.productoActual?.id == producto.id;

              return Container(
                margin: EdgeInsets.only(
                  bottom: 8,
                  left: isSelected ? 8 : 0,
                  right: isSelected ? 8 : 0,
                ),
                decoration: isSelected
                    ? BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.primaryColor,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryColor.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      )
                    : null,
                child: ProductoPreparacionCard(
                  producto: producto,
                  estadoGuardado: widget.estadosPreparacion[producto.id.toString()],
                  onEstadoChanged: (productoId, estado,
                      {double? importeAfectado, String? comentario}) {
                    widget.onGuardarEstadoProducto(
                      productoId.toString(),
                      estado,
                      cantidadNoDisponible: importeAfectado,
                    );
                  },
                  onEscanear: () async {
                    final hasPermission = await PermissionsHelper
                        .requestCameraPermissionWithDialog(context);
                    if (!hasPermission) return;

                    widget.onProductoSeleccionadoChanged(producto.id.toString());
                    widget.onMostrarEscanerChanged(true);
                  },
                  onSustituir: () {
                    widget.onMostrarDialogoSustitucion(
                        context, widget.provider, widget.pedido, producto);
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}