import 'package:flutter/material.dart';
import '../models/preparacion_estado.dart';
import '../services/preparacion_persistence_service.dart';

class ResumenPreparacionWidget extends StatefulWidget {
  final int pedidoId;
  final double montoTotal;
  
  const ResumenPreparacionWidget({
    Key? key,
    required this.pedidoId,
    required this.montoTotal,
  }) : super(key: key);
  
  @override
  State<ResumenPreparacionWidget> createState() => _ResumenPreparacionWidgetState();
}

class _ResumenPreparacionWidgetState extends State<ResumenPreparacionWidget> {
  late PreparacionPersistenceService _persistenceService;
  ResumenPreparacion? _resumen;
  
  @override
  void initState() {
    super.initState();
    _persistenceService = PreparacionPersistenceService();
    _cargarResumen();
  }
  
  Future<void> _cargarResumen() async {
    try {
      final resumen = await _persistenceService.obtenerResumenPreparacion(widget.pedidoId);
      setState(() {
        _resumen = resumen;
      });
    } catch (e) {
      print('Error cargando resumen: $e');
    }
  }
  
  @override
  Widget build(BuildContext context) {
    if (_resumen == null) {
      return const SizedBox.shrink();
    }
    
    final montoFinal = widget.montoTotal - _resumen!.importeNoDisponible;
    
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Resumen de Preparación',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Productos servidos:'),
                Text(
                  '${_resumen!.productosServidos}',
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Productos no disponibles:'),
                Text(
                  '${_resumen!.productosNoDisponibles}',
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Productos sustituidos:'),
                Text(
                  '${_resumen!.productosSustituidos}',
                  style: const TextStyle(
                    color: Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Productos pendientes:'),
                Text(
                  '${_resumen!.productosPendientes}',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            const Divider(),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Importe original:'),
                Text(
                  '€${_resumen!.importeOriginal.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            
            if (_resumen!.importeNoDisponible > 0) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Descuento por no disponibles:'),
                  Text(
                    '-€${_resumen!.importeNoDisponible.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const Divider(),
            ],
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Importe final:',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '€${_resumen!.importeFinal.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: _resumen!.importeFinal < _resumen!.importeOriginal ? Colors.orange : Colors.green,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Barra de progreso
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Progreso: ${(_resumen!.porcentajeCompletado * 100).toStringAsFixed(1)}%',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: _resumen!.porcentajeCompletado,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _resumen!.estaCompleto ? Colors.green : Colors.blue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}