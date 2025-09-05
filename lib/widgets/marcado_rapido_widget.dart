import 'package:flutter/material.dart';
import '../models/pedido.dart';
import '../providers/api_pedidos_provider.dart';
import '../utils/preparacion_utils.dart';
import '../theme/app_theme.dart';

/// Widget optimizado para marcado rápido de productos
class MarcadoRapidoWidget extends StatefulWidget {
  final Pedido pedido;
  final ApiPedidosProvider provider;
  final Function(Producto) onProductoSeleccionado;
  final Producto? productoActual;
  
  const MarcadoRapidoWidget({
    super.key,
    required this.pedido,
    required this.provider,
    required this.onProductoSeleccionado,
    this.productoActual,
  });
  
  @override
  State<MarcadoRapidoWidget> createState() => _MarcadoRapidoWidgetState();
}

class _MarcadoRapidoWidgetState extends State<MarcadoRapidoWidget> {
  bool _procesandoMultiple = false;
  final Set<String> _productosSeleccionados = {};
  
  @override
  Widget build(BuildContext context) {
    final estadisticas = PreparacionUtils.calcularEstadisticasPreparacion(widget.pedido.productos);
    final siguienteProducto = PreparacionUtils.obtenerSiguienteProducto(
      widget.pedido.productos,
      productoActual: widget.productoActual,
    );
    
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
          // Título y estadísticas rápidas
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Acciones Rápidas',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${estadisticas['pendientes']} pendientes',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Botones de acción rápida
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // Marcar siguiente producto
              if (siguienteProducto != null)
                _buildBotonAccionRapida(
                  icono: Icons.skip_next,
                  texto: 'Siguiente',
                  color: AppTheme.primaryColor,
                  onPressed: () => widget.onProductoSeleccionado(siguienteProducto),
                ),
              
              // Marcar producto actual como despachado
              if (widget.productoActual != null && widget.productoActual!.estaPendiente)
                _buildBotonAccionRapida(
                  icono: Icons.check_circle,
                  texto: 'Despachar',
                  color: AppTheme.successColor,
                  onPressed: () => _marcarProductoActual('despachado'),
                ),
              
              // Marcar producto actual como no disponible
              if (widget.productoActual != null && widget.productoActual!.estaPendiente)
                _buildBotonAccionRapida(
                  icono: Icons.cancel,
                  texto: 'No Disponible',
                  color: AppTheme.errorColor,
                  onPressed: () => _marcarProductoActual('no_disponible'),
                ),
              
              // Modo selección múltiple
              _buildBotonAccionRapida(
                icono: _productosSeleccionados.isEmpty ? Icons.checklist : Icons.clear_all,
                texto: _productosSeleccionados.isEmpty ? 'Seleccionar' : 'Limpiar',
                color: _productosSeleccionados.isEmpty ? AppTheme.warningColor : Colors.grey,
                onPressed: _toggleSeleccionMultiple,
              ),
            ],
          ),
          
          // Acciones de selección múltiple
          if (_productosSeleccionados.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.warningColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppTheme.warningColor.withOpacity(0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_productosSeleccionados.length} productos seleccionados',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _procesandoMultiple ? null : () => _marcarMultiples('despachado'),
                          icon: const Icon(Icons.check_circle, size: 16),
                          label: const Text('Despachar Todos'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.successColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _procesandoMultiple ? null : () => _marcarMultiples('no_disponible'),
                          icon: const Icon(Icons.cancel, size: 16),
                          label: const Text('No Disponibles'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.errorColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          
          // Tiempo estimado
          if (estadisticas['pendientes'] > 0) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.timer, size: 16, color: Colors.blue[700]),
                  const SizedBox(width: 8),
                  Text(
                    'Tiempo estimado: ${_formatearTiempo(PreparacionUtils.calcularTiempoEstimado(widget.pedido.productos))}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.blue[700],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
  
  Widget _buildBotonAccionRapida({
    required IconData icono,
    required String texto,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icono, size: 16),
      label: Text(texto),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: const Size(0, 36),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
  
  void _marcarProductoActual(String estado) async {
    if (widget.productoActual == null) return;
    
    final success = await widget.provider.actualizarEstadoProducto(
      widget.pedido.id,
      widget.productoActual!.idProducto.toString(), // Cambiado de id a idProducto
      estado,
      fechaEscaneo: DateTime.now(),
    );
    
    if (success) {
      PreparacionUtils.mostrarFeedback(
        context,
        '${widget.productoActual!.nombreParaMostrar} marcado como ${estado == 'despachado' ? 'despachado' : 'no disponible'}',
        estado == 'despachado' ? TipoFeedback.exito : TipoFeedback.advertencia,
      );
      
      // Navegar al siguiente producto automáticamente
      final siguiente = PreparacionUtils.obtenerSiguienteProducto(
        widget.pedido.productos,
        productoActual: widget.productoActual,
      );
      if (siguiente != null) {
        widget.onProductoSeleccionado(siguiente);
      }
    } else {
      PreparacionUtils.mostrarFeedback(
        context,
        'Error al actualizar el producto',
        TipoFeedback.error,
      );
    }
  }
  
  void _toggleSeleccionMultiple() {
    setState(() {
      if (_productosSeleccionados.isEmpty) {
        // Seleccionar todos los productos pendientes
        for (final producto in widget.pedido.productos) {
          if (producto.estaPendiente) {
            _productosSeleccionados.add(producto.id.toString());
          }
        }
      } else {
        // Limpiar selección
        _productosSeleccionados.clear();
      }
    });
  }
  
  void _marcarMultiples(String estado) async {
    if (_productosSeleccionados.isEmpty) return;
    
    setState(() {
      _procesandoMultiple = true;
    });
    
    final success = await PreparacionUtils.marcarMultiplesProductos(
      widget.provider,
      widget.pedido.id,
      _productosSeleccionados.toList(),
      estado,
    );
    
    setState(() {
      _procesandoMultiple = false;
      _productosSeleccionados.clear();
    });
    
    if (success) {
      PreparacionUtils.mostrarFeedback(
        context,
        'Productos actualizados correctamente',
        TipoFeedback.exito,
      );
    } else {
      PreparacionUtils.mostrarFeedback(
        context,
        'Error al actualizar algunos productos',
        TipoFeedback.error,
      );
    }
  }
  
  String _formatearTiempo(Duration duracion) {
    final minutos = duracion.inMinutes;
    if (minutos < 60) {
      return '${minutos}min';
    } else {
      final horas = minutos ~/ 60;
      final minutosRestantes = minutos % 60;
      return '${horas}h ${minutosRestantes}min';
    }
  }
  
  // Método para manejar selección individual desde la lista
  void toggleSeleccionProducto(String productoId) {
    setState(() {
      if (_productosSeleccionados.contains(productoId)) {
        _productosSeleccionados.remove(productoId);
      } else {
        _productosSeleccionados.add(productoId);
      }
    });
  }
  
  bool isProductoSeleccionado(String productoId) {
    return _productosSeleccionados.contains(productoId);
  }
}