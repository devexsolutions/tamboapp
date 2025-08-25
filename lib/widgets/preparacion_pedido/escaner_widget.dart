import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../models/pedido.dart';
import '../../providers/api_pedidos_provider.dart';

class EscanerWidget extends StatefulWidget {
  final Pedido pedido;
  final ApiPedidosProvider provider;
  final String? productoSeleccionadoId;
  final MobileScannerController scannerController;
  final bool isScanning;
  final Function(String?) onProductoSeleccionadoChanged;
  final Function(BuildContext, ApiPedidosProvider, Pedido, BarcodeCapture)
      onCodigoEscaneado;
  final Function(BuildContext, ApiPedidosProvider, Pedido, String, String)
      onSimuladorPressed;

  const EscanerWidget({
    Key? key,
    required this.pedido,
    required this.provider,
    required this.productoSeleccionadoId,
    required this.scannerController,
    required this.isScanning,
    required this.onProductoSeleccionadoChanged,
    required this.onCodigoEscaneado,
    required this.onSimuladorPressed,
  }) : super(key: key);

  @override
  State<EscanerWidget> createState() => _EscanerWidgetState();
}

class _EscanerWidgetState extends State<EscanerWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        children: [
          if (widget.productoSeleccionadoId != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info, color: Colors.blue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Escanea el código del producto seleccionado con la pistola Bluetooth',
                      style: TextStyle(color: Colors.blue[700]),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      widget.onProductoSeleccionadoChanged(null);
                    },
                    child: const Text('Cancelar'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Estado de conexión Bluetooth
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Row(
              children: [
                Icon(Icons.bluetooth, color: Colors.blue[700]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pistola lectora Bluetooth lista para escanear',
                    style: TextStyle(
                      color: Colors.blue[700],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Icon(Icons.check_circle, color: Colors.green[600]),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Mantener la cámara como opción alternativa
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: MobileScanner(
                controller: widget.scannerController,
                onDetect: (capture) {
                  if (!widget.isScanning) {
                    widget.onCodigoEscaneado(
                        context, widget.provider, widget.pedido, capture);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
