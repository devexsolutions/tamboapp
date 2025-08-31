import 'package:flutter/material.dart';
import '../models/pedido.dart';
import '../utils/preparacion_utils.dart';
import '../theme/app_theme.dart';

/// Widget de navegación inteligente para optimizar el flujo de preparación
class NavegacionInteligenteWidget extends StatefulWidget {
  final Pedido pedido;
  final String? categoriaActual;
  final Producto? productoActual;
  final Function(String) onCategoriaSeleccionada;
  final Function(Producto) onProductoSeleccionado;
  final Function() onMostrarTodos;

  const NavegacionInteligenteWidget({
    super.key,
    required this.pedido,
    this.categoriaActual,
    this.productoActual,
    required this.onCategoriaSeleccionada,
    required this.onProductoSeleccionado,
    required this.onMostrarTodos,
  });

  @override
  State<NavegacionInteligenteWidget> createState() =>
      _NavegacionInteligenteWidgetState();
}

class _NavegacionInteligenteWidgetState
    extends State<NavegacionInteligenteWidget> {
  bool _mostrarNavegacionAvanzada = false;

  @override
  Widget build(BuildContext context) {
    final categorias = _obtenerCategorias();
    final productosCategoria = widget.categoriaActual != null
        ? PreparacionUtils.obtenerProductosPorCategoria(
            widget.pedido.productos,
            widget.categoriaActual!,
          ).where((p) => p.estaPendiente).toList()
        : <Producto>[];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado con toggle de navegación avanzada
          /* Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Navegación Rápida',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _mostrarNavegacionAvanzada = !_mostrarNavegacionAvanzada;
                      });
                    },
                    icon: Icon(
                      _mostrarNavegacionAvanzada ? Icons.expand_less : Icons.expand_more,
                      color: AppTheme.primaryColor,
                    ),
                    tooltip: 'Mostrar/ocultar navegación avanzada',
                  ),
                  IconButton(
                    onPressed: widget.onMostrarTodos,
                    icon: const Icon(Icons.view_list),
                    tooltip: 'Mostrar todos los productos',
                  ),
                ],
              ),
            ],
          ),*/

          // Navegación por categorías
          /* if (categorias.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Categorías',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: categorias.length,
                itemBuilder: (context, index) {
                  final categoria = categorias[index];
                  final isSelected =
                      categoria['nombre'] == widget.categoriaActual;
                  final pendientes = categoria['pendientes'] as int;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      selected: isSelected,
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(categoria['nombre']),
                          if (pendientes > 0) ...[
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.white
                                    : AppTheme.primaryColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                pendientes.toString(),
                                style: TextStyle(
                                  color: isSelected
                                      ? AppTheme.primaryColor
                                      : Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          widget.onCategoriaSeleccionada(categoria['nombre']);
                        }
                      },
                      selectedColor: AppTheme.primaryColor.withOpacity(0.2),
                      checkmarkColor: AppTheme.primaryColor,
                    ),
                  );
                },
              ),
            ),
          ],*/

          // Navegación avanzada
          if (_mostrarNavegacionAvanzada) ...[
            const SizedBox(height: 16),
            _buildNavegacionAvanzada(productosCategoria),
          ],

          // Navegación rápida por productos de la categoría actual
          if (widget.categoriaActual != null &&
              productosCategoria.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Productos en ${widget.categoriaActual}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 60,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: productosCategoria.length,
                itemBuilder: (context, index) {
                  final producto = productosCategoria[index];
                  final isSelected = producto.id == widget.productoActual?.id;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => widget.onProductoSeleccionado(producto),
                      child: Container(
                        width: 120,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryColor.withOpacity(0.1)
                              : Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primaryColor
                                : Colors.grey[300]!,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              producto.nombreParaMostrar,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: isSelected
                                        ? AppTheme.primaryColor
                                        : null,
                                  ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                Icon(
                                  Icons.inventory_2,
                                  size: 12,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  '${producto.cantidad.toInt()}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Colors.grey[600],
                                      ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNavegacionAvanzada(List<Producto> productosCategoria) {
    final estadisticas = PreparacionUtils.calcularEstadisticasPreparacion(
        widget.pedido.productos);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.blue.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Navegación Avanzada',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: Colors.blue[700],
                ),
          ),
          const SizedBox(height: 8),

          // Botones de navegación rápida
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildBotonNavegacion(
                icono: Icons.priority_high,
                texto: 'Urgentes',
                contador: _contarProductosUrgentes(),
                color: AppTheme.errorColor,
                onPressed: () => _navegarAProductosUrgentes(),
              ),
              _buildBotonNavegacion(
                icono: Icons.warning,
                texto: 'Con Observaciones',
                contador: _contarProductosConObservaciones(),
                color: AppTheme.warningColor,
                onPressed: () => _navegarAProductosConObservaciones(),
              ),
              _buildBotonNavegacion(
                icono: Icons.schedule,
                texto: 'Próximos a Vencer',
                contador: _contarProductosProximosVencer(),
                color: Colors.orange,
                onPressed: () => _navegarAProductosProximosVencer(),
              ),
              _buildBotonNavegacion(
                icono: Icons.qr_code,
                texto: 'Sin Código',
                contador: _contarProductosSinCodigo(),
                color: Colors.grey,
                onPressed: () => _navegarAProductosSinCodigo(),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Estadísticas rápidas
          Row(
            children: [
              Expanded(
                child: _buildEstadisticaRapida(
                  'Completado',
                  '${((estadisticas['progreso'] as double) * 100).toInt()}%',
                  AppTheme.successColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildEstadisticaRapida(
                  'Pendientes',
                  estadisticas['pendientes'].toString(),
                  AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildEstadisticaRapida(
                  'No Disponibles',
                  estadisticas['noDisponibles'].toString(),
                  AppTheme.errorColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBotonNavegacion({
    required IconData icono,
    required String texto,
    required int contador,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: contador > 0 ? onPressed : null,
      icon: Icon(icono, size: 14),
      label: Text('$texto ($contador)'),
      style: ElevatedButton.styleFrom(
        backgroundColor: contador > 0 ? color : Colors.grey[300],
        foregroundColor: contador > 0 ? Colors.white : Colors.grey[600],
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        minimumSize: const Size(0, 32),
        textStyle: const TextStyle(fontSize: 12),
      ),
    );
  }

  Widget _buildEstadisticaRapida(String titulo, String valor, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          Text(
            valor,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          Text(
            titulo,
            style: TextStyle(
              color: color,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _obtenerCategorias() {
    final Map<String, int> categoriasPendientes = {};

    for (final producto in widget.pedido.productos) {
      if (producto.estaPendiente && producto.categoria != null) {
        categoriasPendientes[producto.categoria!] =
            (categoriasPendientes[producto.categoria!] ?? 0) + 1;
      }
    }

    return categoriasPendientes.entries
        .map((entry) => {
              'nombre': entry.key,
              'pendientes': entry.value,
            })
        .toList()
      ..sort(
          (a, b) => (b['pendientes'] as int).compareTo(a['pendientes'] as int));
  }

  int _contarProductosUrgentes() {
    // Productos con cantidad alta o características especiales
    return widget.pedido.productos
        .where((p) => p.estaPendiente && (p.cantidad > 5 || p.necesitaAtencion))
        .length;
  }

  int _contarProductosConObservaciones() {
    return widget.pedido.productos
        .where((p) =>
            p.estaPendiente &&
            p.observaciones != null &&
            p.observaciones!.isNotEmpty)
        .length;
  }

  int _contarProductosProximosVencer() {
    final ahora = DateTime.now();
    return widget.pedido.productos.where((p) {
      if (!p.estaPendiente || p.fechaCaducidad == null) return false;
      try {
        final fechaCaducidad = DateTime.parse(p.fechaCaducidad!);
        final diferencia = fechaCaducidad.difference(ahora).inDays;
        return diferencia <= 7 && diferencia >= 0;
      } catch (e) {
        return false;
      }
    }).length;
  }

  int _contarProductosSinCodigo() {
    return widget.pedido.productos
        .where((p) =>
            p.estaPendiente &&
            (p.codigoBarras == null || p.codigoBarras!.isEmpty))
        .length;
  }

  void _navegarAProductosUrgentes() {
    final urgentes = widget.pedido.productos
        .where((p) => p.estaPendiente && (p.cantidad > 5 || p.necesitaAtencion))
        .toList();
    if (urgentes.isNotEmpty) {
      widget.onProductoSeleccionado(urgentes.first);
    }
  }

  void _navegarAProductosConObservaciones() {
    final conObservaciones = widget.pedido.productos
        .where((p) =>
            p.estaPendiente &&
            p.observaciones != null &&
            p.observaciones!.isNotEmpty)
        .toList();
    if (conObservaciones.isNotEmpty) {
      widget.onProductoSeleccionado(conObservaciones.first);
    }
  }

  void _navegarAProductosProximosVencer() {
    final ahora = DateTime.now();
    final proximosVencer = widget.pedido.productos.where((p) {
      if (!p.estaPendiente || p.fechaCaducidad == null) return false;
      try {
        final fechaCaducidad = DateTime.parse(p.fechaCaducidad!);
        final diferencia = fechaCaducidad.difference(ahora).inDays;
        return diferencia <= 7 && diferencia >= 0;
      } catch (e) {
        return false;
      }
    }).toList();
    if (proximosVencer.isNotEmpty) {
      widget.onProductoSeleccionado(proximosVencer.first);
    }
  }

  void _navegarAProductosSinCodigo() {
    final sinCodigo = widget.pedido.productos
        .where((p) =>
            p.estaPendiente &&
            (p.codigoBarras == null || p.codigoBarras!.isEmpty))
        .toList();
    if (sinCodigo.isNotEmpty) {
      widget.onProductoSeleccionado(sinCodigo.first);
    }
  }
}
