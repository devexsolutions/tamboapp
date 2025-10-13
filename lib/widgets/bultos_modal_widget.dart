import 'package:flutter/material.dart';
import 'dart:convert';
import '../providers/api_pedidos_provider.dart';
import '../models/pedido.dart';
import '../services/api_service.dart';
import 'package:provider/provider.dart';

class BultosModalWidget extends StatefulWidget {
  final String? pedidoId;
  final Pedido? pedido;
  final VoidCallback? onGuardado;

  const BultosModalWidget({
    super.key,
    this.pedidoId,
    this.pedido,
    this.onGuardado,
  });

  static Future<Map<String, int>?> mostrarConId(
    BuildContext context,
    String pedidoId, {
    Pedido? pedido,
    VoidCallback? onGuardado,
  }) async {
    return await showDialog<Map<String, int>>(
      context: context,
      barrierDismissible: false,
      builder: (context) => BultosModalWidget(
        pedidoId: pedidoId,
        pedido: pedido,
        onGuardado: onGuardado,
      ),
    );
  }

  static Future<bool?> mostrar(BuildContext context, Pedido pedido) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => BultosModalWidget(pedido: pedido),
    );
  }

  @override
  State<BultosModalWidget> createState() => _BultosModalWidgetState();
}

class _BultosModalWidgetState extends State<BultosModalWidget> {
  int _seco = 0;
  int _refrigerado = 0;
  int _congelado = 0;
  int _otro = 0;
  bool _guardando = false;

  int get _totalBultos => _seco + _refrigerado + _congelado + _otro;

  @override
  void initState() {
    super.initState();
    _cargarDatosExistentes();
  }

  String _generarObservacionesBultos() {
    final total = _seco + _refrigerado + _congelado + _otro;
    return 'Seco: $_seco<br/>Refrigerado: $_refrigerado<br/>Congelado: $_congelado<br/>Otros: $_otro<br/>Total Bultos: $total';
  }

  void _parsearFormatoHTML(String texto) {
    // Parsear formato: "Seco: X<br/>Refrigerado: Y<br/>Congelado: Z<br/>Otros: W<br/>Total Bultos: T"
    final regex = RegExp(r'(\w+):\s*(\d+)');
    final matches = regex.allMatches(texto);

    for (final match in matches) {
      final tipo = match.group(1)?.toLowerCase();
      final valor = int.tryParse(match.group(2) ?? '0') ?? 0;

      switch (tipo) {
        case 'seco':
          _seco = valor;
          break;
        case 'refrigerado':
          _refrigerado = valor;
          break;
        case 'congelado':
          _congelado = valor;
          break;
        case 'otros':
          _otro = valor;
          break;
      }
    }

    // _actualizarTotal();
  }

  void _cargarDatosExistentes() {
    final observaciones = widget.pedido?.observacionesBultos;
    if (observaciones != null && observaciones.isNotEmpty) {
      if (observaciones.contains('<br/>')) {
        // Formato HTML
        _parsearFormatoHTML(observaciones);
      } else {
        // Formato JSON (compatibilidad hacia atrás)
        _parsearFormatoJSON(observaciones);
      }
    }
    // No se realiza pre-rellenado si no hay observaciones, los contadores inician en 0.
  }

  void _parsearFormatoJSON(String rawData) {
    // Primer decode: convierte el string JSON escapado a string normal
    if (rawData.startsWith('"') && rawData.endsWith('"')) {
      rawData = json.decode(rawData);
      print('After first decode: $rawData');
    }

    // Segundo decode: convierte el string JSON a objeto Map
    final Map<String, dynamic> bultosData = json.decode(rawData);
    print('Parsed data: $bultosData');

    setState(() {
      _seco = (bultosData['seco'] ?? 0).toInt();
      _refrigerado = (bultosData['refrigerado'] ?? 0).toInt();
      _congelado = (bultosData['congelado'] ?? 0).toInt();
      _otro = (bultosData['otro'] ?? 0).toInt();
    });
  }

  void _guardarBultos() async {
    if (widget.pedido == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: No se encontró información del pedido'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _guardando = true;
    });

    try {
      // Usar el formato de texto legible en lugar de JSON
      final observacionesBultos = _generarObservacionesBultos();

      await ApiService().actualizarObservacionesBultos(
        widget.pedido!.id,
        observacionesBultos, // Enviar texto directamente, no JSON
      );

      if (mounted) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bultos guardados exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        widget.onGuardado?.call();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar bultos: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _guardando = false;
        });
      }
    }
  }

  Widget _buildCampoNumerico({
    required String label,
    required int valor,
    required ValueChanged<int> onChanged,
    required IconData icono,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
        color: color.withOpacity(0.05),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icono, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Flexible(
                child: IconButton(
                  onPressed: valor > 0 ? () => onChanged(valor - 1) : null,
                  icon: const Icon(Icons.remove_circle_outline),
                  color: color,
                  iconSize: 24,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 24,
                    minHeight: 24,
                  ),
                ),
              ),
              Flexible(
                child: Container(
                  width: 32,
                  height: 28,
                  decoration: BoxDecoration(
                    border: Border.all(color: color),
                    borderRadius: BorderRadius.circular(4),
                    color: Colors.white,
                  ),
                  child: Center(
                    child: Text(
                      valor.toString(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ),
                ),
              ),
              Flexible(
                child: IconButton(
                  onPressed: valor < 20 ? () => onChanged(valor + 1) : null,
                  icon: const Icon(Icons.add_circle_outline),
                  color: color,
                  iconSize: 24,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 24,
                    minHeight: 24,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 500,
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.inventory_2,
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Información de Bultos',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed:
                        _guardando ? null : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            // Contenido
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Especifica la cantidad de bultos por tipo:',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 20),
                    // Grid de campos
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.2,
                      children: [
                        _buildCampoNumerico(
                          label: 'Seco',
                          valor: _seco,
                          onChanged: (valor) => setState(() => _seco = valor),
                          icono: Icons.inventory,
                          color: Colors.brown,
                        ),
                        _buildCampoNumerico(
                          label: 'Refrigerado',
                          valor: _refrigerado,
                          onChanged: (valor) =>
                              setState(() => _refrigerado = valor),
                          icono: Icons.ac_unit,
                          color: Colors.blue,
                        ),
                        _buildCampoNumerico(
                          label: 'Congelado',
                          valor: _congelado,
                          onChanged: (valor) =>
                              setState(() => _congelado = valor),
                          icono: Icons.severe_cold,
                          color: Colors.cyan,
                        ),
                        _buildCampoNumerico(
                          label: 'Otro',
                          valor: _otro,
                          onChanged: (valor) => setState(() => _otro = valor),
                          icono: Icons.category,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Total
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        border: Border.all(color: Colors.green[300]!),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.summarize,
                            color: Colors.green[700],
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Total bultos: $_totalBultos',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Botones
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.grey, width: 0.5),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed:
                        _guardando ? null : () => Navigator.of(context).pop(),
                    child: const Text('Cancelar'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: _guardando ? null : _guardarBultos,
                    icon: _guardando
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save),
                    label: Text(_guardando ? 'Guardando...' : 'Guardar'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
