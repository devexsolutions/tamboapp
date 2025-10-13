import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:tambo_admin/models/pedido.dart';

class GeocodingService {
  // Centro y radio por defecto para sesgar a la tienda de Cáceres
  LatLng _defaultBiasCenter() => LatLng(39.474114, -6.3757399);
  double _defaultBiasRadiusKm() => 7.0;

  // Construye viewbox: west,south,east,north (aprox. 1° lat ~ 111.32 km; 1° lon ~ 85 km cerca de 40°N)
  String _buildViewboxAround(LatLng center, double radiusKm) {
    final double dLat = radiusKm / 111.32;
    final double dLon = radiusKm / 85.0;
    final double west = center.longitude - dLon;
    final double east = center.longitude + dLon;
    final double south = center.latitude - dLat;
    final double north = center.latitude + dLat;
    return '$west,$south,$east,$north';
  }

  bool _shouldBiasForQuery(String? q) {
    if (q == null) return false;
    final s = q.toLowerCase();
    return s.contains('cáceres') || s.contains('caceres') || RegExp(r'\b10\d{3}\b').hasMatch(s);
  }

  bool _shouldBiasForDireccion(DireccionEntrega? d) {
    if (d == null) return false;
    final city = (d.ciudad ?? '').toLowerCase();
    final prov = (d.provincia ?? '').toLowerCase();
    final cp = (d.codigoPostal ?? '').trim();
    return city.contains('cáceres') ||
        city.contains('caceres') ||
        prov.contains('cáceres') ||
        prov.contains('caceres') ||
        RegExp(r'^10\d{3}$').hasMatch(cp);
  }

  void _maybeApplyBias(Map<String, String> params, {String? q, DireccionEntrega? direccion}) {
    if (_shouldBiasForQuery(q) || _shouldBiasForDireccion(direccion)) {
      final vb = _buildViewboxAround(_defaultBiasCenter(), _defaultBiasRadiusKm());
      params['viewbox'] = vb;
      params['bounded'] = '1';
    }
  }

  String _stripDiacritics(String s) {
    const Map<String, String> map = {
      'á': 'a', 'à': 'a', 'ä': 'a', 'â': 'a', 'ã': 'a', 'å': 'a',
      'Á': 'A', 'À': 'A', 'Ä': 'A', 'Â': 'A', 'Ã': 'A', 'Å': 'A',
      'é': 'e', 'è': 'e', 'ë': 'e', 'ê': 'e',
      'É': 'E', 'È': 'E', 'Ë': 'E', 'Ê': 'E',
      'í': 'i', 'ì': 'i', 'ï': 'i', 'î': 'i',
      'Í': 'I', 'Ì': 'I', 'Ï': 'I', 'Î': 'I',
      'ó': 'o', 'ò': 'o', 'ö': 'o', 'ô': 'o', 'õ': 'o',
      'Ó': 'O', 'Ò': 'O', 'Ö': 'O', 'Ô': 'O', 'Õ': 'O',
      'ú': 'u', 'ù': 'u', 'ü': 'u', 'û': 'u',
      'Ú': 'U', 'Ù': 'U', 'Ü': 'U', 'Û': 'U',
      'ñ': 'n', 'Ñ': 'N',
      'ç': 'c', 'Ç': 'C',
    };
    final sb = StringBuffer();
    for (final ch in s.runes) {
      final str = String.fromCharCode(ch);
      sb.write(map[str] ?? str);
    }
    return sb.toString();
  }
  final Map<String, LatLng> _cache = {};
  final Map<String, LatLng> _cacheTexto = {};

  // Throttle global: 1 petición/segundo (plan gratuito Maps.co)
  DateTime? _lastRequestAt;
  final Duration _minInterval = const Duration(milliseconds: 1100);

  Future<void> _throttle() async {
    final last = _lastRequestAt;
    if (last != null) {
      final diff = DateTime.now().difference(last);
      if (diff < _minInterval) {
        await Future.delayed(_minInterval - diff);
      }
    }
    _lastRequestAt = DateTime.now();
  }

  // API key de Maps.co
  final String mapsCoApiKey;
  GeocodingService({required this.mapsCoApiKey});

  String _normalizarCalle(String calle) {
    // Eliminar prefijo de 3 caracteres del id de azu_direcciones si existe (p.ej. "01 ")
    calle = _limpiarPrefijoIdDireccion(calle);

    var c = calle.trim();
    // Expandir abreviaturas comunes
    c = c.replaceAll(RegExp(r'^\s*C\.\s*', caseSensitive: false), 'Calle ');
    c = c.replaceAll(RegExp(r'^\s*Av\.\s*', caseSensitive: false), 'Avenida ');

    c = c.replaceAll(RegExp(r'\bnº\b', caseSensitive: false), '');
    c = c.replaceAll(RegExp(r'\bnum\.?\b', caseSensitive: false), '');
    c = c.replaceAll('#', '');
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

  // Helper: elimina los 3 primeros caracteres si son un id (dos dígitos y espacio, o tres dígitos)
  String _limpiarPrefijoIdDireccion(String s) {
    if (s.length >= 3) {
      final prefijo3 = s.substring(0, 3);
      final esDosDigitosMasEspacio =
          RegExp(r'^\d{2}\s$').hasMatch(prefijo3); // p.ej. "01 "
      final esTresDigitos = RegExp(r'^\d{3}$').hasMatch(prefijo3); // p.ej. "123"
      if (esDosDigitosMasEspacio || esTresDigitos) {
        return s.substring(3).trim();
      }
    }
    return s;
  }

  String _buildQuery(DireccionEntrega d) {
    final parts = <String>[];
    if ((d.calle ?? '').trim().isNotEmpty) {
      parts.add(_normalizarCalle(d.calle!.trim()));
    }
    if ((d.codigoPostal ?? '').trim().isNotEmpty) {
      parts.add(d.codigoPostal!.trim());
    }
    if ((d.ciudad ?? '').trim().isNotEmpty) {
      parts.add(d.ciudad!.trim());
    }
    if ((d.provincia ?? '').trim().isNotEmpty) {
      parts.add(d.provincia!.trim());
    }
    parts.add('España');

    final seen = <String>{};
    final normalized = <String>[];
    for (final p in parts) {
      final key = p.toLowerCase();
      if (!seen.contains(key)) {
        seen.add(key);
        normalized.add(p);
      }
    }
    return normalized.join(', ');
  }

  Future<LatLng?> geocodeDireccion(DireccionEntrega direccion) async {
    final queryPrimaria = _buildQuery(direccion);
    if (queryPrimaria.isEmpty) return null;

    if (_cache.containsKey(queryPrimaria)) return _cache[queryPrimaria];

    Future<LatLng?> _buscar(String q) async {
      final params = <String, String>{
        'q': q,
        'limit': '1',
        'api_key': mapsCoApiKey,
      };
      _maybeApplyBias(params, q: q, direccion: direccion);
      final uri = Uri.https('geocode.maps.co', '/search', params);
      try {
        print('🛰️ [Maps.co] q="$q"');
      await _throttle();
      final resp = await http.get(
        uri,
        headers: {'User-Agent': 'tamboapp/1.0 (reparto_mapa)'},
      );
      if (resp.statusCode == 200) {
          final List data = json.decode(resp.body) as List;
          if (data.isNotEmpty) {
            final lat = double.tryParse(data[0]['lat']?.toString() ?? '');
            final lon = double.tryParse(data[0]['lon']?.toString() ?? '');
            if (lat != null && lon != null) {
              return LatLng(lat, lon);
            }
          } else {
            print('ℹ️ [Maps.co] sin resultados para "$q"');
          }
        } else if (resp.statusCode == 429) {
        print('⏳ [Maps.co] 429 (rate limit), esperando y reintentando una vez...');
        await Future.delayed(const Duration(milliseconds: 1600));
        await _throttle();
        final resp2 = await http.get(
          uri,
          headers: {'User-Agent': 'tamboapp/1.0 (reparto_mapa)'},
        );
        if (resp2.statusCode == 200) {
          final List data = json.decode(resp2.body) as List;
          if (data.isNotEmpty) {
            final lat = double.tryParse(data[0]['lat']?.toString() ?? '');
            final lon = double.tryParse(data[0]['lon']?.toString() ?? '');
            if (lat != null && lon != null) {
              return LatLng(lat, lon);
            }
          }
        } else {
          print('❌ [Maps.co] status=${resp2.statusCode} body=${resp2.body}');
        }
      } else {
        print('❌ [Maps.co] status=${resp.statusCode} body=${resp.body}');
      }
      } catch (e) {
        print('❌ Geocoding exception (Maps.co): $e');
      }
      return null;
    }

    // Intento 1
    print('🔎 [GeocodeDireccion] intento 1: "$queryPrimaria"');
    LatLng? result = await _buscar(queryPrimaria);
    String usedQuery = queryPrimaria;

    // Intento 2
    if (result == null) {
      final cp = (direccion.codigoPostal ?? '').trim();
      final calle = (direccion.calle ?? '').trim();
      final q2 = [
        if (calle.isNotEmpty) _normalizarCalle(calle),
        if (cp.isNotEmpty) cp,
        'España',
      ].join(', ');
      print('🔎 [GeocodeDireccion] intento 2: "$q2"');
      usedQuery = q2;
      result = await _buscar(q2);
    }

    // Intento 3
    if (result == null) {
      final calle = (direccion.calle ?? '').trim();
      final q3 = [
        if (calle.isNotEmpty) _normalizarCalle(calle),
        'España',
      ].join(', ');
      print('🔎 [GeocodeDireccion] intento 3: "$q3"');
      usedQuery = q3;
      result = await _buscar(q3);
    }

    // Intento 4 (estructurado): street/city/postalcode/country
    if (result == null) {
      final street = _normalizarCalle((direccion.calle ?? '').trim());
      final city = (direccion.ciudad ?? '').trim();
      final county = (direccion.provincia ?? '').trim();
      final postalcode = (direccion.codigoPostal ?? '').trim();

      final params = <String, String>{
        'limit': '1',
        'api_key': mapsCoApiKey,
      };
      if (street.isNotEmpty) params['street'] = street;
      if (city.isNotEmpty) params['city'] = city;
      if (county.isNotEmpty) params['county'] = county;
      if (postalcode.isNotEmpty) params['postalcode'] = postalcode;
      params['country'] = 'España';

      _maybeApplyBias(params, direccion: direccion);
      _maybeApplyBias(params, direccion: direccion);

      final uri = Uri.https('geocode.maps.co', '/search', params);
      print('🔎 [GeocodeDireccion] intento 4 (estructurado Maps.co): ${uri.query}');
      try {
        final resp = await http.get(
          uri,
          headers: {'User-Agent': 'tamboapp/1.0 (reparto_mapa)'},
        );
        if (resp.statusCode == 200) {
          final List data = json.decode(resp.body) as List;
          if (data.isNotEmpty) {
            final lat = double.tryParse(data[0]['lat']?.toString() ?? '');
            final lon = double.tryParse(data[0]['lon']?.toString() ?? '');
            if (lat != null && lon != null) {
              result = LatLng(lat, lon);
              usedQuery = 'STRUCTURED_MAPS_CO';
            }
          } else {
            print('ℹ️ [Maps.co] sin resultados (estructurado)');
          }
        } else if (resp.statusCode == 429) {
        print('⏳ [Maps.co] 429 (estructurado), esperando y reintentando una vez...');
        await Future.delayed(const Duration(milliseconds: 1600));
        await _throttle();
        final resp2 = await http.get(
          uri,
          headers: {'User-Agent': 'tamboapp/1.0 (reparto_mapa)'},
        );
        if (resp2.statusCode == 200) {
          final List data = json.decode(resp2.body) as List;
          if (data.isNotEmpty) {
            final lat = double.tryParse(data[0]['lat']?.toString() ?? '');
            final lon = double.tryParse(data[0]['lon']?.toString() ?? '');
            if (lat != null && lon != null) {
              result = LatLng(lat, lon);
              usedQuery = 'STRUCTURED_MAPS_CO';
            }
          }
        } else {
          print('❌ [Maps.co] status=${resp2.statusCode} body=${resp2.body}');
        }
      } else {
        print('❌ Geocoding error (estructurado Maps.co): ${resp.statusCode} body=${resp.body}');
      }
      } catch (e) {
        print('❌ Geocoding exception (estructurado Maps.co): $e');
      }
    }

    // Intento 5 (estructurado sin acentos)
    if (result == null) {
      final streetRaw = _normalizarCalle((direccion.calle ?? '').trim());
      String streetStructured = streetRaw;
      final m = RegExp(r'^(.*?),(?:\s*)?(\d+)\b').firstMatch(streetRaw);
      if (m != null) {
        streetStructured = '${m.group(1)!.trim()} ${m.group(2)!.trim()}';
      } else {
        streetStructured = streetRaw.replaceAll(',', ' ').trim();
      }

      final cityAscii = _stripDiacritics((direccion.ciudad ?? '').trim());
      final countyAscii = _stripDiacritics((direccion.provincia ?? '').trim());
      final postalcode = (direccion.codigoPostal ?? '').trim();
      final countryAscii = _stripDiacritics('España');
      final streetAscii = _stripDiacritics(streetStructured);

      final params2 = <String, String>{
        'limit': '1',
        'api_key': mapsCoApiKey,
      };
      if (streetAscii.isNotEmpty) params2['street'] = streetAscii;
      if (cityAscii.isNotEmpty) params2['city'] = cityAscii;
      if (countyAscii.isNotEmpty) params2['county'] = countyAscii;
      if (postalcode.isNotEmpty) params2['postalcode'] = postalcode;
      params2['country'] = countryAscii;
      _maybeApplyBias(params2, direccion: direccion);
      _maybeApplyBias(params2, direccion: direccion);

      final uri2 = Uri.https('geocode.maps.co', '/search', params2);
      print('🔎 [GeocodeDireccion] intento 5 (estructurado sin acentos): ${uri2.query}');
      try {
        await _throttle();
        final resp2 = await http.get(
          uri2,
          headers: {'User-Agent': 'tamboapp/1.0 (reparto_mapa)'},
        );
        if (resp2.statusCode == 200) {
          final List data = json.decode(resp2.body) as List;
          if (data.isNotEmpty) {
            final lat = double.tryParse(data[0]['lat']?.toString() ?? '');
            final lon = double.tryParse(data[0]['lon']?.toString() ?? '');
            if (lat != null && lon != null) {
              result = LatLng(lat, lon);
              usedQuery = 'STRUCTURED_ASCII';
            }
          }
        } else if (resp2.statusCode == 429) {
          print('⏳ [Maps.co] 429 (estructurado ASCII), esperando y reintentando una vez...');
          await Future.delayed(const Duration(milliseconds: 1600));
          await _throttle();
          final resp3 = await http.get(
            uri2,
            headers: {'User-Agent': 'tamboapp/1.0 (reparto_mapa)'},
          );
          if (resp3.statusCode == 200) {
            final List data = json.decode(resp3.body) as List;
            if (data.isNotEmpty) {
              final lat = double.tryParse(data[0]['lat']?.toString() ?? '');
              final lon = double.tryParse(data[0]['lon']?.toString() ?? '');
              if (lat != null && lon != null) {
                result = LatLng(lat, lon);
                usedQuery = 'STRUCTURED_ASCII';
              }
            }
          }
        }
      } catch (e) {
        print('❌ Geocoding exception (estructurado ASCII): $e');
      }
    }

    // Intento 6 (solo postalcode + país)
    if (result == null) {
      final postalcode = (direccion.codigoPostal ?? '').trim();
      if (postalcode.isNotEmpty) {
        final params3 = <String, String>{
        'limit': '1',
        'api_key': mapsCoApiKey,
        'postalcode': postalcode,
        'country': 'España',
      };
      _maybeApplyBias(params3, direccion: direccion);
        _maybeApplyBias(params3, direccion: direccion);
        final uri3 = Uri.https('geocode.maps.co', '/search', params3);
        print('🔎 [GeocodeDireccion] intento 6 (solo CP): ${uri3.query}');
        try {
          await _throttle();
          final resp4 = await http.get(
            uri3,
            headers: {'User-Agent': 'tamboapp/1.0 (reparto_mapa)'},
          );
          if (resp4.statusCode == 200) {
            final List data = json.decode(resp4.body) as List;
            if (data.isNotEmpty) {
              final lat = double.tryParse(data[0]['lat']?.toString() ?? '');
              final lon = double.tryParse(data[0]['lon']?.toString() ?? '');
              if (lat != null && lon != null) {
                result = LatLng(lat, lon);
                usedQuery = 'STRUCTURED_POSTAL_ONLY';
              }
            }
          } else if (resp4.statusCode == 429) {
            print('⏳ [Maps.co] 429 (CP), esperando y reintentando una vez...');
            await Future.delayed(const Duration(milliseconds: 1600));
            await _throttle();
            final resp5 = await http.get(
              uri3,
              headers: {'User-Agent': 'tamboapp/1.0 (reparto_mapa)'},
            );
            if (resp5.statusCode == 200) {
              final List data = json.decode(resp5.body) as List;
              if (data.isNotEmpty) {
                final lat = double.tryParse(data[0]['lat']?.toString() ?? '');
                final lon = double.tryParse(data[0]['lon']?.toString() ?? '');
                if (lat != null && lon != null) {
                  result = LatLng(lat, lon);
                  usedQuery = 'STRUCTURED_POSTAL_ONLY';
                }
              }
            }
          }
        } catch (e) {
          print('❌ Geocoding exception (solo CP): $e');
        }
      }
    }

    if (result != null) {
      print('✅ [GeocodeDireccion] éxito: "$usedQuery" -> (${result.latitude}, ${result.longitude})');
      _cache[queryPrimaria] = result;
      return result;
    }
    print('⚠️ [GeocodeDireccion] sin resultados para la dirección tras 6 intentos.');
    return null;
  }

  /// Geocodifica una dirección libre en texto usando Nominatim.
  /// Devuelve LatLng o null si no hay resultados.
  Future<LatLng?> geocodeTexto(String direccion) async {
    final String normalizada = _normalizarTextoDireccion(direccion);

    final bool tieneCaceres = normalizada.toLowerCase().contains('cáceres');
    final bool tieneEspana = normalizada.toLowerCase().contains('españa');

    // Intento 1: añadir Cáceres y España solo si faltan
    final String intento1 = [
      normalizada,
      if (!tieneCaceres) 'Cáceres',
      if (!tieneEspana) 'España',
    ].join(', ');

    // Intento 2: fuerza "Calle ..." + Cáceres + España si se detecta calle
    final String intento2 = normalizada.contains('Calle')
        ? '${normalizada.split(',').first}, Cáceres, España'
        : intento1;

    // Intento 3: reemplazo de abreviaturas en caso de que se haya colado
    final String intento3 =
        normalizada.replaceAll('C.', 'Calle').replaceAll('Av.', 'Avenida');

    final List<String> intentos = [intento1, intento2, intento3];

    for (int i = 0; i < intentos.length; i++) {
      final q = intentos[i];
      print('🔎 [GeocodeTexto] intento ${i + 1}: "$q"');
      final LatLng? r = await _doGeocode(q);
      if (r != null) {
        print('✅ [GeocodeTexto] éxito: "$q" -> (${r.latitude}, ${r.longitude})');
        return r;
      }
    }
    print('⚠️ [GeocodeTexto] sin resultados para "$normalizada" tras ${intentos.length} intentos');
    return null;
  }

  String _normalizarTextoDireccion(String raw) {
    // Saneamos posible prefijo de id en texto libre
    String s = _limpiarPrefijoIdDireccion(raw);

    s = s.trim();
    s = s.replaceAll(RegExp(r'\bC\.\b', caseSensitive: false), 'Calle ');
    s = s.replaceAll(RegExp(r'\bAv\.\b', caseSensitive: false), 'Avenida ');
    s = s.replaceAll(RegExp(r'\s+'), ' ');
    s = s.replaceAll(';', ',').replaceAll(',,', ',');
    if (!s.toLowerCase().contains('españa')) {
      s = '$s, España';
    }
    return s;
  }

  Future<LatLng?> _doGeocode(String query) async {
    try {
      final cached = _cacheTexto[query];
      if (cached != null) return cached;

      print('🛰️ [Maps.co] q="$query"');
      final params = <String, String>{
        'q': query,
        'limit': '1',
        'api_key': mapsCoApiKey,
      };
      _maybeApplyBias(params, q: query);
      final uri = Uri.https('geocode.maps.co', '/search', params);

      await _throttle();
      final response = await http.get(
        uri,
        headers: {'User-Agent': 'tamboapp/1.0 (+contacto@tamboapp.local)'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          final item = data.first;
          final lat = double.tryParse(item['lat']?.toString() ?? '');
          final lon = double.tryParse(item['lon']?.toString() ?? '');
          if (lat != null && lon != null) {
            final coords = LatLng(lat, lon);
            _cacheTexto[query] = coords;
            return coords;
          }
        } else {
          print('ℹ️ [Maps.co] sin resultados para "$query"');
        }
      } else if (response.statusCode == 429) {
        print('⏳ [Maps.co] 429 (texto), esperando y reintentando una vez...');
        await Future.delayed(const Duration(milliseconds: 1600));
        await _throttle();
        final response2 = await http.get(
          uri,
          headers: {'User-Agent': 'tamboapp/1.0 (+contacto@tamboapp.local)'},
        );
        if (response2.statusCode == 200) {
          final List<dynamic> data = jsonDecode(response2.body);
          if (data.isNotEmpty) {
            final item = data.first;
            final lat = double.tryParse(item['lat']?.toString() ?? '');
            final lon = double.tryParse(item['lon']?.toString() ?? '');
            if (lat != null && lon != null) {
              final coords = LatLng(lat, lon);
              _cacheTexto[query] = coords;
              return coords;
            }
          }
        } else {
          print('❌ [Maps.co] status=${response2.statusCode} para "$query"');
        }
      } else {
        print('❌ [Maps.co] status=${response.statusCode} para "$query"');
      }
      return null;
    } catch (e) {
      print('❌ [Maps.co] exception: $e para "$query"');
      return null;
    }
  }
}
