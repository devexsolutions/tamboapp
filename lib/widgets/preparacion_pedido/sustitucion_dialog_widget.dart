import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../providers/api_pedidos_provider.dart';
import '../../models/pedido.dart';
import '../../utils/permissions_helper.dart';

class SustitucionDialogWidget {
  static void mostrar(
    BuildContext context,
    ApiPedidosProvider provider,
    Pedido pedido,
    Producto producto,
  ) {
    final nombreController = TextEditingController();
    final skuController = TextEditingController();
    final observacionesController = TextEditingController();
    final cantidadController = TextEditingController(
      text: producto.cantidad.toString(),
    );

    final scannerController = MobileScannerController();
    bool isScanning = false;
    bool showScanner = false;
    bool isLoading = false;
    bool isValidatingProduct = false;
    String? errorMessage;
    List<Map<String, dynamic>> productosEncontrados = [];
    Map<String, dynamic>? productoSeleccionado;

    // Debounce timer para evitar demasiadas llamadas a la API
    Timer? _debounceTimer;

    Future<void> validarProducto(String query, StateSetter setState) async {
      print('🔍 INICIO validarProducto con query: "$query"');

      // Cancelar timer anterior si existe
      _debounceTimer?.cancel();

      if (query.trim().isEmpty) {
        print('📝 Query vacío, limpiando resultados');
        setState(() {
          productosEncontrados = [];
          productoSeleccionado = null;
          errorMessage = null;
          isValidatingProduct = false;
        });
        return;
      }

      // Evitar búsquedas muy cortas
      if (query.trim().length < 2) {
        print(
            '📝 Query muy corto (${query.length} caracteres), esperando más texto');
        setState(() {
          productosEncontrados = [];
          productoSeleccionado = null;
          errorMessage = null;
          isValidatingProduct = false;
        });
        return;
      }

      // Debounce de 500ms para evitar demasiadas llamadas
      _debounceTimer = Timer(const Duration(milliseconds: 500), () async {
        print('🚀 Iniciando búsqueda para: "$query"');
        setState(() {
          isValidatingProduct = true;
          errorMessage = null;
        });

        try {
          print('📡 Llamando a provider.buscarProductos...');
          final productos = await provider.buscarProductos(query);
          print('✅ Respuesta recibida: ${productos.length} productos');

          // Debug detallado de los productos
          if (productos.isNotEmpty) {
            print('📦 Primeros productos encontrados:');
            for (int i = 0; i < productos.length && i < 3; i++) {
              final producto = productos[i];
              print('   $i. ${producto['nombre']} (SKU: ${producto['sku']})');
            }
          } else {
            print('📭 No se encontraron productos');
          }

          setState(() {
            productosEncontrados = productos;
            productoSeleccionado = null;
            isValidatingProduct = false;
            if (productos.isEmpty) {
              errorMessage =
                  'No se encontraron productos que coincidan con "$query"';
            } else {
              errorMessage = null;
            }
          });

          print(
              '🎯 Estado actualizado: ${productos.length} productos, error: $errorMessage');
        } catch (e, stackTrace) {
          print('💥 ERROR en validarProducto: $e');
          print('📍 Stack trace: $stackTrace');

          setState(() {
            productosEncontrados = [];
            productoSeleccionado = null;
            errorMessage = 'Error de conexión: ${e.toString()}';
            isValidatingProduct = false;
          });
        }
      });
    }

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Sustituir Producto'),
            content: SizedBox(
              width: MediaQuery.of(context).size.width * 0.9,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Información del producto original
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Producto original:',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(producto.nombre ?? 'Sin nombre'),
                          Text('SKU: ${producto.sku}'),
                          Text('Cantidad: ${producto.cantidad}'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Campo de búsqueda por nombre
                    TextField(
                      controller: nombreController,
                      decoration: const InputDecoration(
                        labelText: 'Buscar producto por nombre',
                        hintText: 'Escribe para buscar...',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        print('🔤 Texto cambiado: "$value"');
                        validarProducto(value, setState);
                      },
                    ),
                    const SizedBox(height: 16),

                    // Campo SKU - MOVIDO AQUÍ PARA COINCIDIR CON LA IMAGEN
                    TextField(
                      controller: skuController,
                      decoration: const InputDecoration(
                        labelText: 'SKU del producto sustituto',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        validarProducto(value, setState);
                      },
                    ),
                    const SizedBox(height: 16),

                    // Botón de escáner - REORGANIZADO
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final hasPermission =
                              await PermissionsHelper.requestCameraPermission();
                          if (hasPermission) {
                            setState(() {
                              showScanner = !showScanner;
                            });
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Se requiere permiso de cámara para escanear códigos'),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.qr_code_scanner),
                        label: const Text('Escanear código'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),

                    // Widget del escáner
                    if (showScanner) ...[
                      const SizedBox(height: 16),
                      Container(
                        height: 200,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: MobileScanner(
                            controller: scannerController,
                            onDetect: (capture) {
                              if (!isScanning && capture.barcodes.isNotEmpty) {
                                isScanning = true;
                                final barcode = capture.barcodes.first.rawValue;
                                if (barcode != null) {
                                  setState(() {
                                    skuController.text = barcode;
                                    showScanner = false;
                                    isScanning = false;
                                  });
                                  validarProducto(barcode, setState);
                                }
                              }
                            },
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Campo cantidad
                    TextField(
                      controller: cantidadController,
                      decoration: const InputDecoration(
                        labelText: 'Cantidad',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),

                    // Campo observaciones
                    TextField(
                      controller: observacionesController,
                      decoration: const InputDecoration(
                        labelText: 'Observaciones (opcional)',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),

                    // Indicador de carga
                    if (isValidatingProduct) ...[
                      Container(
                        padding: const EdgeInsets.all(8),
                        child: const Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 8),
                            Text('Buscando productos...'),
                          ],
                        ),
                      ),
                    ],

                    // Lista de productos encontrados - MOVIDA AL FINAL
                    if (productosEncontrados.isNotEmpty) ...[
                      Container(
                        margin: const EdgeInsets.only(top: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.blue[50],
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(8),
                                  topRight: Radius.circular(8),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.list,
                                      color: Colors.blue[700], size: 16),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${productosEncontrados.length} producto(s) encontrado(s)',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue[700],
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 150,
                              child: ListView.builder(
                                itemCount: productosEncontrados.length,
                                itemBuilder: (context, index) {
                                  final producto = productosEncontrados[index];
                                  final isSelected =
                                      productoSeleccionado == producto;

                                  return ListTile(
                                    dense: true,
                                    leading: Radio<Map<String, dynamic>>(
                                      value: producto,
                                      groupValue: productoSeleccionado,
                                      onChanged: (value) {
                                        setState(() {
                                          productoSeleccionado = value;
                                          skuController.text =
                                              value?['referencia'] ?? '';
                                        });
                                      },
                                    ),
                                    title: Text(
                                      producto['texto_web'] ?? 'Sin nombre',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'SKU: ${producto['referencia'] ?? 'N/A'}',
                                          style: const TextStyle(fontSize: 10),
                                        ),
                                        if (producto['precio'] != null)
                                          Text(
                                            'Precio: \$${producto['precio']}',
                                            style:
                                                const TextStyle(fontSize: 10),
                                          ),
                                      ],
                                    ),
                                    selected: isSelected,
                                    selectedTileColor: Colors.blue[50],
                                    onTap: () {
                                      setState(() {
                                        productoSeleccionado = producto;
                                        skuController.text =
                                            producto['referencia'] ?? '';
                                      });
                                    },
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Mensaje de error
                    if (errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(8),
                        margin: const EdgeInsets.only(top: 8),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red[200]!),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error, color: Colors.red[700], size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                errorMessage!,
                                style: TextStyle(
                                  color: Colors.red[700],
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  _debounceTimer?.cancel();
                  scannerController.dispose();
                  Navigator.of(context).pop();
                },
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () async {
                        // Validaciones
                        if (productoSeleccionado == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text(
                                    'Debe seleccionar un producto de la lista')),
                          );
                          return;
                        }

                        final cantidad =
                            double.tryParse(cantidadController.text);
                        if (cantidad == null || cantidad <= 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content:
                                    Text('Debe ingresar una cantidad válida')),
                          );
                          return;
                        }

                        setState(() {
                          isLoading = true;
                        });

                        try {
                          // Llamar al API para actualizar el estado del producto
                          await provider.actualizarEstadoProducto(
                            pedido.id,
                            producto.id.toString() ?? '',
                            'sustituido',
                            observaciones:
                                observacionesController.text.trim().isNotEmpty
                                    ? observacionesController.text.trim()
                                    : null,
                            productoSustitutoNombre:
                                productoSeleccionado!['texto_web'],
                            productoSustitutoSku:
                                productoSeleccionado!['referencia'],
                            cantidadSustitucion: cantidad,
                          );

                          _debounceTimer?.cancel();
                          scannerController.dispose();
                          Navigator.of(context).pop();

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Producto sustituido exitosamente'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        } catch (e) {
                          setState(() {
                            isLoading = false;
                          });

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error al sustituir producto: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                child: isLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Sustituir'),
              ),
            ],
          );
        },
      ),
    );
  }
}
