// Motor de cálculo del costo real de un viaje.
//
//   costo_viaje = km × (combustible_km + desgaste_km) + peajes + estacionamiento
//
//   combustible_km = consumo (L/100 km) / 100 × precio del litro
//   desgaste_km    = Σ (costo_ítem / vida_útil_km)

import '../models/trip.dart';
import '../models/vehicle.dart';

/// Velocidad promedio estimada (km/h) para calcular el tiempo de viaje.
/// En ciudad la moto se mueve un poco más rápido en el tránsito; en ruta, al revés.
double averageSpeed(VehicleKind kind, double km) {
  final urban = km <= 25;
  if (kind == VehicleKind.car) return urban ? 30 : 80;
  return urban ? 34 : 75;
}

CostBreakdown tripCost({
  required Vehicle? vehicle,
  required VehicleKind kind,
  required double km,
  required double fuelPrice,
  required double tolls,
  required double parking,
}) {
  // Si el usuario todavía no cargó ese tipo de vehículo, se usa uno de referencia.
  final v = vehicle ?? referenceVehicle(kind);
  return CostBreakdown(
    vehicleName: v.name,
    fuel: km * v.fuelPerKm(fuelPrice),
    wear: km * v.wearPerKm,
    tolls: tolls,
    parking: parking,
    hours: km / averageSpeed(kind, km),
  );
}

/// Vehículos "promedio" usados cuando el usuario no cargó el suyo.
Vehicle referenceVehicle(VehicleKind kind) => kind == VehicleKind.car
    ? Vehicle(id: 'ref-car', kind: kind, name: 'Auto de referencia', consumption: 7.0)
    : Vehicle(id: 'ref-moto', kind: kind, name: 'Moto de referencia', consumption: 2.2);

/// Resultado de comparar auto y moto para un viaje.
class Recommendation {
  const Recommendation({
    required this.mode,
    required this.title,
    required this.explanation,
    required this.savings,
    required this.fuelOnlyRatio,
    required this.realRatio,
  });

  /// 'Auto' o 'Moto'.
  final String mode;
  final String title;
  final String explanation;

  /// Diferencia de costo entre las dos opciones.
  final double savings;

  /// Cuántas veces más caro es el auto contando solo nafta, y contando todo.
  final double fuelOnlyRatio;
  final double realRatio;
}

Recommendation recommend({
  required CostBreakdown car,
  required CostBreakdown moto,
  required WeatherSnapshot? weather,
}) {
  final cheaper = moto.total <= car.total ? 'Moto' : 'Auto';
  final savings = (car.total - moto.total).abs();
  final fuelRatio = moto.fuel <= 0 ? 0.0 : car.fuel / moto.fuel;
  // Para comparar "solo nafta" contra "costo real" se usan nafta + desgaste,
  // sin peajes ni estacionamiento (que no dependen del vehículo en sí).
  final motoKm = moto.fuel + moto.wear;
  final realRatio = motoKm <= 0 ? 0.0 : (car.fuel + car.wear) / motoKm;
  final pct = car.total <= 0 ? 0 : (savings / car.total * 100).round();

  if (cheaper == 'Moto' && (weather?.badForMoto ?? false)) {
    return Recommendation(
      mode: 'Auto',
      title: 'Hoy conviene el auto',
      explanation:
          'La moto sería ${_moneyShort(savings)} más barata, pero ${weather!.reason.toLowerCase()}. '
          'Por seguridad te recomendamos el auto.',
      savings: savings,
      fuelOnlyRatio: fuelRatio,
      realRatio: realRatio,
    );
  }
  return Recommendation(
    mode: cheaper,
    title: cheaper == 'Moto' ? 'Conviene la moto' : 'Conviene el auto',
    explanation: cheaper == 'Moto'
        ? 'Ahorrás ${_moneyShort(savings)} ($pct %) frente al auto, contando nafta y desgaste.'
        : 'El auto sale ${_moneyShort(savings)} menos que la moto en este recorrido.',
    savings: savings,
    fuelOnlyRatio: fuelRatio,
    realRatio: realRatio,
  );
}

String _moneyShort(double v) {
  final s = v.round().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return '\$$b';
}
