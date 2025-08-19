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
  final Function(BuildContext, ApiPedidosProvider, Pedido, BarcodeCapture) onCodigoEscaneado;
  final Function(BuildContext, ApiPedidosProvider, Pedido, String, String) onSimuladorPressed;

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
                      'Escanea el código del producto seleccionado',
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

          // Simulador de códigos para testing
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.science, color: Colors.green[700]),
                    const SizedBox(width: 8),
                    Text(
                      'Simulador de Códigos (Testing)',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildSimuladorButton(context, widget.provider, widget.pedido,
                        '8411700026139', 'Leche Central Lechera'),
                    _buildSimuladorButton(context, widget.provider, widget.pedido,
                        '2303800001368', 'Plátanos de Canarias'),
                    _buildSimuladorButton(context, widget.provider, widget.pedido,
                        '1234567890123', 'Pechuga de Pollo'),
                    _buildSimuladorButton(context, widget.provider, widget.pedido,
                        '7501000123456', 'Pan Bimbo'),
                    _buildSimuladorButton(context, widget.provider, widget.pedido,
                        '3033710065967', 'Yogur Danone'),
                    _buildSimuladorButton(context, widget.provider, widget.pedido,
                        '9999999999999', 'Código Inexistente'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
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

  Widget _buildSimuladorButton(
      BuildContext context, ApiPedidosProvider provider, Pedido pedido, String codigo, String nombre) {
    return ElevatedButton(
      onPressed: () {
        widget.onSimuladorPressed(context, provider, pedido, codigo, nombre);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green[100],
        foregroundColor: Colors.green[800],
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            codigo,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            nombre,
            style: const TextStyle(
              fontSize: 8,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}