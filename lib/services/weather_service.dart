// Servicios externos de ubicación y clima.
//
// - Ubicación: paquete geolocator (GPS del celular o ubicación del navegador).
// - Clima: API pública de Open-Meteo (https://open-meteo.com), sin clave.
// - Búsqueda de lugares: API de geocodificación de Open-Meteo.
//
// Si algo falla (sin internet, permiso denegado), la app sigue funcionando:
// se usa Mendoza como ubicación por defecto y el clima queda como "no disponible".

import 'dart:convert';
import 'dart:math' as math;

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../models/trip.dart';

class Place {
  const Place(this.name, this.lat, this.lon);
  final String name;
  final double lat;
  final double lon;
}

/// Centro de Mendoza: ubicación por defecto.
const mendoza = Place('Mendoza', -32.8895, -68.8458);

class WeatherService {
  WeatherService._();

  /// Ubicación actual del dispositivo, o null si no hay permiso.
  static Future<Place?> currentLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 12),
        ),
      );
      return Place('Mi ubicación', pos.latitude, pos.longitude);
    } catch (_) {
      return null;
    }
  }

  /// Busca un lugar por nombre (priorizando Argentina).
  static Future<Place?> search(String name) async {
    final query = name.trim();
    if (query.isEmpty) return null;
    try {
      final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
        'name': query,
        'count': '1',
        'language': 'es',
        'countryCode': 'AR',
      });
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return null;
      final results = (jsonDecode(res.body) as Map)['results'] as List?;
      if (results == null || results.isEmpty) return null;
      final r = results.first as Map;
      return Place(
        r['name'] as String? ?? query,
        (r['latitude'] as num).toDouble(),
        (r['longitude'] as num).toDouble(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Distancia estimada por calle entre dos lugares, en km.
  /// Se calcula la distancia en línea recta (fórmula de Haversine) y se
  /// multiplica por 1,3 porque las calles no van en línea recta.
  static double roadDistanceKm(Place a, Place b) {
    const earthRadius = 6371.0;
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(b.lat - a.lat);
    final dLon = rad(b.lon - a.lon);
    final h = math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(a.lat)) * math.cos(rad(b.lat)) * math.pow(math.sin(dLon / 2), 2);
    final straight = 2 * earthRadius * math.asin(math.sqrt(h));
    return straight * 1.3;
  }

  /// Clima actual en un lugar.
  static Future<WeatherSnapshot?> current(Place place) async {
    try {
      final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': place.lat.toString(),
        'longitude': place.lon.toString(),
        'current': 'temperature_2m,precipitation,weather_code,wind_speed_10m',
        'hourly': 'precipitation_probability',
        'forecast_hours': '3',
        'timezone': 'auto',
      });
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return null;
      final data = jsonDecode(res.body) as Map;
      final cur = data['current'] as Map;
      final probs = ((data['hourly'] as Map?)?['precipitation_probability'] as List?)
              ?.whereType<num>()
              .toList() ??
          const <num>[];
      return evaluate(
        temperature: (cur['temperature_2m'] as num).toDouble(),
        precipitation: (cur['precipitation'] as num?)?.toDouble() ?? 0,
        code: (cur['weather_code'] as num?)?.toInt() ?? 0,
        wind: (cur['wind_speed_10m'] as num?)?.toDouble() ?? 0,
        rainChance: probs.isEmpty ? 0 : probs.reduce(math.max).toDouble(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Decide si el clima desaconseja la moto.
  static WeatherSnapshot evaluate({
    required double temperature,
    required double precipitation,
    required int code,
    required double wind,
    required double rainChance,
  }) {
    final description = describe(code);
    String reason = '';
    if (code >= 95) {
      reason = 'Hay tormenta';
    } else if (code >= 71 && code <= 86) {
      reason = 'Está nevando';
    } else if (precipitation > 0.2 || (code >= 51 && code <= 67) || (code >= 80 && code <= 82)) {
      reason = 'Está lloviendo';
    } else if (rainChance >= 60) {
      reason = 'Hay ${rainChance.round()} % de probabilidad de lluvia';
    } else if (wind >= 40) {
      reason = 'Hay viento fuerte (${wind.round()} km/h)';
    } else if (temperature <= 3) {
      reason = 'Hace mucho frío (${temperature.round()} °C)';
    } else if (temperature >= 38) {
      reason = 'Hace mucho calor (${temperature.round()} °C)';
    }
    return WeatherSnapshot(
      temperature: temperature,
      description: description,
      badForMoto: reason.isNotEmpty,
      reason: reason,
    );
  }

  /// Traduce el código de clima de la OMM a texto.
  static String describe(int code) {
    if (code == 0) return 'Despejado';
    if (code <= 2) return 'Parcialmente nublado';
    if (code == 3) return 'Nublado';
    if (code == 45 || code == 48) return 'Niebla';
    if (code >= 51 && code <= 57) return 'Llovizna';
    if (code >= 61 && code <= 67) return 'Lluvia';
    if (code >= 71 && code <= 77) return 'Nieve';
    if (code >= 80 && code <= 82) return 'Chaparrones';
    if (code >= 85 && code <= 86) return 'Nevadas';
    if (code >= 95) return 'Tormenta';
    return 'Variable';
  }
}
