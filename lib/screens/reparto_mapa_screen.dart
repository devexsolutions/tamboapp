import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:tambo_admin/screens/reparto_detalle_screen.dart';
import 'package:tambo_admin/services/geocoding_service.dart';
import 'package:tambo_admin/models/pedido.dart';
import 'package:tambo_admin/providers/api_pedidos_provider.dart';

class RepartoMapaScreen extends StatefulWidget {
  const RepartoMapaScreen({Key? key}) : super(key: key);

  @override
  State<RepartoMapaScreen> createState() => _RepartoMapaScreenState();
}

class _RepartoMapaScreenState extends State<RepartoMapaScreen> {
  final MapController _mapController = MapController();
  bool _mapListo = false;
  LatLng? _coordsCentrado;
  bool _centradoManual = false;
  final GeocodingService _geocoding =
      GeocodingService(mapsCoApiKey: '68e15683dc239797547318quefc883a');
  final String _direccionTienda = 'C. Alfonso IX, 25, 10004 Cáceres, España';
  final LatLng _coordsTiendaFallback = const LatLng(39.47649, -6.37224);

  List<Marker> _markers = [];
  bool _loading = true;
  LatLng _initialCenter = const LatLng(40.4168, -3.7038); // Madrid por defecto
  double _initialZoom = 5.5;

  // Dirección fija de la tienda para el marcador

  @override
  void initState() {
    super.initState();
    // Cargar pedidos (si no hay) y preparar el mapa tras la carga
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<ApiPedidosProvider>();
      provider.limpiarFiltros();
      if (provider.totalPedidos == 0) {
        await provider.cargarPedidos(refresh: true);
      }
      await _centrarEnDireccionFija();
      await _prepareMarkers();
    });
  }

  Future<void> _centrarEnDireccionFija() async {
    // Dirección fija: C. Alfonso IX, 25, Centro-Casco Antiguo, 10004 Cáceres
    final direccion = DireccionEntrega(
      calle: 'C. Alfonso IX, 25',
      ciudad: 'Cáceres',
      codigoPostal: '10004',
      provincia: 'Cáceres',
      pais: 'España',
    );
    final coords = await _geocoding.geocodeDireccion(direccion);
    if (coords != null) {
      setState(() {
        _initialCenter = coords;
        _initialZoom = 16.0;
        _centradoManual = true;
        _coordsCentrado = coords;
      });
      // Forzar centrado respetando el estado del controlador
      _safeMove(coords, 16.0);
    } else {
      print('❌ No se pudo geocodificar la dirección fija');
    }
  }

  bool _esEnReparto(Pedido p) {
    final e = p.estado.trim();
    return e == '7' || e == '8';
  }

  // Pequeña utilidad para mejorar la geocodificación eliminando "nº / no. / n." y espacios extra
  String _normalizarCalle(String calle) {
    var c = calle.trim();
    // Expandir abreviaturas comunes al inicio
    c = c.replaceAll(RegExp(r'^\s*C\.\s*', caseSensitive: false), 'Calle ');
    c = c.replaceAll(RegExp(r'^\s*Av\.\s*', caseSensitive: false), 'Avenida ');
    // Eliminar indicaciones de número y caracteres problemáticos
    c = c.replaceAll(RegExp(r'\bnº\b', caseSensitive: false), '');
    c = c.replaceAll(RegExp(r'\bno\.?\b', caseSensitive: false), '');
    c = c.replaceAll(RegExp(r'\bnum\.?\b', caseSensitive: false), '');
    c = c.replaceAll('#', '');
    // Compactar espacios y quitar coma final
    c = c.replaceAll(RegExp(r'\s+'), ' ').trim();
    c = c.replaceAll(RegExp(r',\s*$'), '');
    // Prefijar tipo de vía si falta
    final startsWithTipoVia = RegExp(
      r'^(Calle|Avenida|Av\.|Plaza|Paseo|Carretera|Ctra\.|Camino)\b',
      caseSensitive: false,
    );
    if (!startsWithTipoVia.hasMatch(c) && c.isNotEmpty) {
      c = 'Calle $c';
    }
    return c;
  }

  DireccionEntrega _direccionConDefaults(DireccionEntrega original) {
    final calleRaw = original.calle;
    final calle = _normalizarCalle(calleRaw);
    final codigoPostalRaw = original.codigoPostal;
    final codigoPostal =
        codigoPostalRaw.trim().isNotEmpty ? codigoPostalRaw.trim() : '10004';
    final ciudadRaw = original.ciudad;
    final ciudad = ciudadRaw.trim().isNotEmpty ? ciudadRaw.trim() : 'Cáceres';
    final provinciaRaw = original.provincia;
    final provincia =
        provinciaRaw.trim().isNotEmpty ? provinciaRaw.trim() : 'Cáceres';
    final paisRaw = original.pais;
    final pais = paisRaw.trim().isNotEmpty ? paisRaw.trim() : 'España';

    final normalizada = DireccionEntrega(
      calle: calle.isNotEmpty ? calle : 'Calle Alfonso IX, 25',
      ciudad: ciudad,
      codigoPostal: codigoPostal,
      provincia: provincia,
      pais: pais,
      instrucciones: original.instrucciones,
    );
    print(
        '🔧 [MAP] Dirección normalizada: "${normalizada.calle}, ${normalizada.codigoPostal}, ${normalizada.ciudad}, ${normalizada.provincia}, ${normalizada.pais}"');
    return normalizada;
  }

  // Construye una dirección robusta para geocodificación por texto
  String _buildDireccionTexto(DireccionEntrega d) {
    final cp = d.codigoPostal.trim();
    final calle = _normalizarCalle(d.calle.trim());
    final ciudad = d.ciudad.trim().isNotEmpty ? d.ciudad.trim() : 'Cáceres';
    final provincia =
        d.provincia.trim().isNotEmpty ? d.provincia.trim() : 'Cáceres';
    final pais = d.pais.trim().isNotEmpty ? d.pais.trim() : 'España';

    // Partes con deduplicación (case-insensitive)
    final partes = <String>[];
    if (calle.isNotEmpty) partes.add(calle);
    if (cp.isNotEmpty) partes.add(cp);
    if (ciudad.isNotEmpty) partes.add(ciudad);
    if (provincia.isNotEmpty) partes.add(provincia);
    if (pais.isNotEmpty) partes.add(pais);

    final seen = <String>{};
    final normalized = <String>[];
    for (final p in partes) {
      final key = p.toLowerCase();
      if (!seen.contains(key)) {
        seen.add(key);
        normalized.add(p);
      }
    }

    final direccionTexto = normalized.join(', ');
    print('🧭 [MAP] Dirección texto construida: "$direccionTexto"');
    return direccionTexto;
  }

  Future<void> _prepareMarkers() async {
    final provider = Provider.of<ApiPedidosProvider>(context, listen: false);

    final List<Marker> markers = [];
    LatLng? firstCoordinate;

    // 1) Marcador de la tienda (con logs)
    final LatLng tiendaCoords =
        await _geocoding.geocodeTexto(_direccionTienda) ??
            _coordsTiendaFallback;
    print(
        '🏬 [MAP] Marcador tienda en: (${tiendaCoords.latitude}, ${tiendaCoords.longitude})');
    firstCoordinate ??= tiendaCoords;
    markers.add(
      Marker(
        width: 44,
        height: 44,
        point: tiendaCoords,
        child: const CircleAvatar(
          radius: 22,
          backgroundColor: Colors.transparent,
          backgroundImage: AssetImage('assets/images/store_marker.png'),
        ),
      ),
    );

    // 2) Pedidos en reparto (rojo) — verificación numérica del estado '7'
    final pedidosEnReparto = provider.pedidos
        .where(_esEnReparto)
        .where((p) => p.clienteObj?.direccionEntrega != null)
        .toList();
    print('📦 [MAP] Pedidos en reparto candidatos: ${pedidosEnReparto.length}');

    for (final pedido in pedidosEnReparto) {
      final direccionRaw = pedido.clienteObj!.direccionEntrega!;
      final direccion = _direccionConDefaults(direccionRaw);
      final coords = await _geocoding.geocodeDireccion(direccion);
      if (coords != null) {
        firstCoordinate ??= coords;
        markers.add(
          Marker(
            width: 40,
            height: 40,
            point: coords,
            child: InkWell(
              onTap: () => _mostrarInfoPedido(pedido),
              child: const Icon(Icons.location_on, color: Colors.red, size: 36),
            ),
          ),
        );
        print(
            '📍 [MAP] Pedido ${pedido.id} (en reparto) -> (${coords.latitude}, ${coords.longitude}) estado=${pedido.estado}');
      } else {
        final dirStr = _buildDireccionTexto(direccion);
        print(
            '⚠️ [MAP] Pedido ${pedido.id} sin coords (en reparto). estado=${pedido.estado} dir="$dirStr"');
      }
    }

    // 3) Pedidos SERVIDOS (estado numérico 2) — mostrar todos (con fallback a tienda si no hay dirección)
    final pedidosServidos =
        provider.pedidos.where((p) => p.estado.trim() == '2').toList();
    print('📦 [MAP] Pedidos servidos candidatos: ${pedidosServidos.length}');

    for (var i = 0; i < pedidosServidos.length; i++) {
      final pedido = pedidosServidos[i];
      LatLng coords;

      final entrega = pedido.tipoEntrega.toLowerCase().trim();
      // Aceptar variantes: 'domicilio', 'domicilio_express' y 'envio'
      final esDomicilio = entrega.contains('domicilio') || entrega == 'envio';

      // Dirección conocida (si viene en el listado)
      DireccionEntrega? dirEntrega = pedido.clienteObj?.direccionEntrega;

      // Intentar enriquecer si es a domicilio pero sin dirección
      if (esDomicilio && dirEntrega == null) {
        final fetched =
            await Provider.of<ApiPedidosProvider>(context, listen: false)
                .obtenerPedidoPorId(pedido.id, actualizarLocal: true);

        if (fetched?.clienteObj?.direccionEntrega != null) {
          dirEntrega = fetched!.clienteObj!.direccionEntrega!;
          print('🧭 [MAP] Dirección enriquecida para pedido ${pedido.id}');
        } else {
          print('⚠️ [MAP] Pedido ${pedido.id} sigue sin dirección tras fetch.');
        }
      }

      if (esDomicilio && dirEntrega != null) {
        final direccion = _direccionConDefaults(dirEntrega);
        final geocoded = await _geocoding.geocodeDireccion(direccion);
        if (geocoded != null) {
          coords = geocoded;
          firstCoordinate ??= coords;
          print(
              '📍 [MAP] Pedido ${pedido.id} (servido, domicilio) -> (${coords.latitude}, ${coords.longitude}) estado=${pedido.estado}');
        } else {
          final texto = _buildDireccionTexto(direccion);
          final byText = await _geocoding.geocodeTexto(texto);
          if (byText != null) {
            coords = byText;
            firstCoordinate ??= coords;
            print(
                '📍 [MAP] Pedido ${pedido.id} (servido, domicilio) por texto -> (${coords.latitude}, ${coords.longitude}) estado=${pedido.estado} addr="$texto"');
          } else {
            coords = _offsetAround(tiendaCoords, i);
            print(
                '⚠️ [MAP] Pedido ${pedido.id} (servido, domicilio) sin coords, fallback tienda -> (${coords.latitude}, ${coords.longitude}) estado=${pedido.estado}');
          }
        }
      } else {
        // Recogida en tienda o sin dirección: colocar alrededor de la tienda
        coords = _offsetAround(tiendaCoords, i);
        print(
            '🏬 [MAP] Pedido ${pedido.id} (servido, recogida/sin dirección) -> (${coords.latitude}, ${coords.longitude}) estado=${pedido.estado}');
      }

      markers.add(
        Marker(
          width: 40,
          height: 40,
          point: coords,
          child: InkWell(
            onTap: () => _mostrarInfoPedido(pedido),
            child:
                const Icon(Icons.location_on, color: Colors.orange, size: 36),
          ),
        ),
      );
    }

    setState(() {
      _markers = markers;
      _loading = false;
      if (firstCoordinate != null && !_centradoManual) {
        _initialCenter = firstCoordinate!;
        _initialZoom = 12.0;
      }
    });

    if (_centradoManual && _coordsCentrado != null) {
      _safeMove(_coordsCentrado!, 16.0);
    }

    print('🗺️ Marcadores creados: ${markers.length}');
  }

  void _mostrarInfoPedido(Pedido pedido) {
    final nombreCliente = pedido.clienteObj?.nombre ?? pedido.cliente;
    final telefonoCliente = pedido.clienteObj?.telefono ?? 'No disponible';
    final dirEntrega = pedido.clienteObj?.direccionEntrega;
    final direccionCompleta = dirEntrega != null
        ? _buildDireccionTexto(_direccionConDefaults(dirEntrega))
        : 'Dirección no disponible';
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pedido #${pedido.id}',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Cliente: $nombreCliente'),
            Text('Teléfono: $telefonoCliente'),
            const SizedBox(height: 8),
            Text('Dirección: $direccionCompleta'),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.info_outline),
                  label: const Text('Ver detalle'),
                  onPressed: () {
              Navigator.pop(ctx);
              // Limpiar filtros y búsqueda antes de navegar al detalle
              final provider =
                  Provider.of<ApiPedidosProvider>(context, listen: false);
              provider.limpiarFiltros();
              // Navegar al detalle y limpiar filtros al volver
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RepartoDetalleScreen(pedido: pedido),
                ),
              ).then((_) {
                provider.limpiarFiltros();
              });
                  },
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.navigation),
                  label: const Text('Abrir en Maps'),
                  onPressed: () {
                    // Podrías abrir un intent externo con la dirección en Google/Apple Maps
                    Navigator.pop(ctx);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mapa de Reparto'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _coordsCentrado ?? _initialCenter,
                initialZoom: _initialZoom,
                onMapReady: _onMapReady,
              ),
              children: [
                // Fondo limpio sin POIs
                TileLayer(
                  urlTemplate:
                      'https://{s}.basemaps.cartocdn.com/light_nolabels/{z}/{x}/{y}{r}.png',
                  subdomains: const ['a', 'b', 'c', 'd'],
                  retinaMode: true,
                  userAgentPackageName: 'tamboapp',
                  // attributionBuilder: (_) => const Text('© OpenStreetMap contributors © CARTO'),
                ),
                // Sólo etiquetas (nombres de calles/zonas) sin añadir POIs
                TileLayer(
                  urlTemplate:
                      'https://{s}.basemaps.cartocdn.com/light_only_labels/{z}/{x}/{y}{r}.png',
                  subdomains: const ['a', 'b', 'c', 'd'],
                  retinaMode: true,
                  userAgentPackageName: 'tamboapp',
                  // attributionBuilder: (_) =>
                  // const Text('© OpenStreetMap contributors © CARTO'),
                ),
                MarkerLayer(
                  markers: _markers,
                ),
              ],
            ),
    );
  }

  void _onMapReady() {
    _mapListo = true;
    if (_centradoManual && _coordsCentrado != null) {
      _safeMove(_coordsCentrado!, 16.0);
    }
  }

  void _safeMove(LatLng target, double zoom) {
    if (_mapListo) {
      try {
        _mapController.move(target, zoom);
      } catch (_) {}
    } else {
      _coordsCentrado = target;
    }
  }

  LatLng _offsetAround(LatLng center, int index) {
    // offsets predefinidos para repartir en cruz/diagonal alrededor de la tienda
    const offsets = [
      [0.00025, 0.00000],
      [-0.00025, 0.00000],
      [0.00000, 0.00025],
      [0.00000, -0.00025],
      [0.00018, 0.00018],
      [-0.00018, 0.00018],
      [0.00018, -0.00018],
      [-0.00018, -0.00018],
      [0.00032, 0.00012],
      [-0.00032, 0.00012],
      [0.00012, -0.00032],
      [-0.00012, -0.00032],
    ];
    final o = offsets[index % offsets.length];
    return LatLng(center.latitude + o[0], center.longitude + o[1]);
  }
}
