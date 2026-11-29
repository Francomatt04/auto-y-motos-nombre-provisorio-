// Modelos de un viaje: el costo desglosado de cada vehículo y el registro
// que se guarda en el historial.

import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;

/// Costo de un viaje para UN vehículo, separado por concepto.
class CostBreakdown {
  const CostBreakdown({
    required this.vehicleName,
    required this.fuel,
    required this.wear,
    required this.tolls,
    required this.parking,
    required this.hours,
  });

  final String vehicleName;
  final double fuel;
  final double wear;
  final double tolls;
  final double parking;

  /// Tiempo estimado de viaje, en horas.
  final double hours;

  double get total => fuel + wear + tolls + parking;

  Map<String, dynamic> toMap() => {
        'vehicleName': vehicleName,
        'fuel': fuel,
        'wear': wear,
        'tolls': tolls,
        'parking': parking,
        'hours': hours,
      };

  factory CostBreakdown.fromMap(Map<String, dynamic>? data, {double legacyTotal = 0}) {
    if (data == null) {
      // Viajes guardados con la versión anterior: solo tenían el total.
      return CostBreakdown(
        vehicleName: '',
        fuel: legacyTotal,
        wear: 0,
        tolls: 0,
        parking: 0,
        hours: 0,
      );
    }
    double n(String k) => (data[k] as num?)?.toDouble() ?? 0;
    return CostBreakdown(
      vehicleName: data['vehicleName'] as String? ?? '',
      fuel: n('fuel'),
      wear: n('wear'),
      tolls: n('tolls'),
      parking: n('parking'),
      hours: n('hours'),
    );
  }
}

/// Resumen del clima guardado junto con el viaje.
class WeatherSnapshot {
  const WeatherSnapshot({
    required this.temperature,
    required this.description,
    required this.badForMoto,
    this.reason = '',
  });

  final double temperature;
  final String description;
  final bool badForMoto;
  final String reason;

  Map<String, dynamic> toMap() => {
        'temperature': temperature,
        'description': description,
        'badForMoto': badForMoto,
        'reason': reason,
      };

  static WeatherSnapshot? fromMap(Map<String, dynamic>? data) {
    if (data == null) return null;
    return WeatherSnapshot(
      temperature: (data['temperature'] as num?)?.toDouble() ?? 0,
      description: data['description'] as String? ?? '',
      badForMoto: data['badForMoto'] as bool? ?? false,
      reason: data['reason'] as String? ?? '',
    );
  }
}

/// Un viaje guardado en el historial.
class TripRecord {
  TripRecord({
    this.id = '',
    required this.origin,
    required this.destination,
    required this.kilometers,
    required this.car,
    required this.moto,
    required this.mode,
    this.weather,
    DateTime? date,
  }) : date = date ?? DateTime.now();

  final String id;
  final String origin;
  final String destination;
  final double kilometers;
  final CostBreakdown car;
  final CostBreakdown moto;

  /// Vehículo que el usuario confirmó que usó: 'Auto' o 'Moto'.
  final String mode;
  final WeatherSnapshot? weather;
  final DateTime date;

  bool get usedMoto => mode == 'Moto';
  CostBreakdown get chosen => usedMoto ? moto : car;
  CostBreakdown get other => usedMoto ? car : moto;
  double get chosenCost => chosen.total;

  /// Cuánto se ahorró (positivo) o gastó de más (negativo) frente a la otra opción.
  double get savings => other.total - chosen.total;

  Map<String, dynamic> toMap() => {
        'origin': origin,
        'destination': destination,
        'kilometers': kilometers,
        'car': car.toMap(),
        'moto': moto.toMap(),
        // Totales también por separado, para consultar fácil en la consola.
        'costCar': car.total,
        'costMoto': moto.total,
        'mode': mode,
        if (weather != null) 'weather': weather!.toMap(),
        'date': Timestamp.fromDate(date),
      };

  factory TripRecord.fromMap(String id, Map<String, dynamic> data) {
    Map<String, dynamic>? sub(String key) =>
        data[key] is Map ? Map<String, dynamic>.from(data[key] as Map) : null;
    return TripRecord(
      id: id,
      origin: data['origin'] as String? ?? '',
      destination: data['destination'] as String? ?? '',
      kilometers: (data['kilometers'] as num?)?.toDouble() ?? 0,
      car: CostBreakdown.fromMap(sub('car'),
          legacyTotal: (data['costCar'] as num?)?.toDouble() ?? 0),
      moto: CostBreakdown.fromMap(sub('moto'),
          legacyTotal: (data['costMoto'] as num?)?.toDouble() ?? 0),
      mode: data['mode'] as String? ?? 'Auto',
      weather: WeatherSnapshot.fromMap(sub('weather')),
      date: (data['date'] as Timestamp?)?.toDate(),
    );
  }
}
