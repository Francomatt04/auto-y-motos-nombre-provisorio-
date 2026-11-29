// Modelo de vehículo y de sus ítems de mantenimiento.
//
// La idea central de la app: cada kilómetro gasta combustible Y desgasta
// piezas. Por eso cada vehículo tiene una lista de ítems de mantenimiento,
// cada uno con su costo y su vida útil en km. El desgaste por km es:
//
//   desgaste_km = Σ ( costo_ítem / vida_útil_km )

import 'package:cloud_firestore/cloud_firestore.dart' show FieldValue;
import 'package:flutter/material.dart';

enum VehicleKind { car, moto }

/// Tipos de combustible. El precio de cada uno se configura en la app.
enum FuelType {
  superFuel('Nafta súper'),
  premium('Nafta premium'),
  diesel('Diésel');

  const FuelType(this.label);
  final String label;

  static FuelType fromName(String? name) => FuelType.values.firstWhere(
        (f) => f.name == name,
        orElse: () => FuelType.superFuel,
      );
}

class MaintenanceItem {
  MaintenanceItem({
    required this.id,
    required this.name,
    required this.cost,
    required this.lifeKm,
    this.lastDoneKm = 0,
  });

  final String id;
  final String name;

  /// Costo de reemplazo o servicio, en pesos.
  final double cost;

  /// Cada cuántos km hay que hacerlo.
  final int lifeKm;

  /// Kilometraje del vehículo la última vez que se hizo.
  final int lastDoneKm;

  /// Cuánto "se gasta" de este ítem por cada km recorrido.
  double get costPerKm => lifeKm <= 0 ? 0 : cost / lifeKm;

  /// Km que faltan para el próximo cambio, según el kilometraje actual.
  int remainingKm(int odometer) => lastDoneKm + lifeKm - odometer;

  /// Porcentaje de vida útil ya consumido (0 a 1).
  double usedFraction(int odometer) {
    if (lifeKm <= 0) return 0;
    return ((odometer - lastDoneKm) / lifeKm).clamp(0.0, 1.0).toDouble();
  }

  MaintenanceItem copyWith({
    String? name,
    double? cost,
    int? lifeKm,
    int? lastDoneKm,
  }) =>
      MaintenanceItem(
        id: id,
        name: name ?? this.name,
        cost: cost ?? this.cost,
        lifeKm: lifeKm ?? this.lifeKm,
        lastDoneKm: lastDoneKm ?? this.lastDoneKm,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'cost': cost,
        'lifeKm': lifeKm,
        'lastDoneKm': lastDoneKm,
      };

  factory MaintenanceItem.fromMap(Map<String, dynamic> data) => MaintenanceItem(
        id: data['id'] as String? ?? UniqueKey().toString(),
        name: data['name'] as String? ?? '',
        cost: (data['cost'] as num?)?.toDouble() ?? 0,
        lifeKm: (data['lifeKm'] as num?)?.toInt() ?? 0,
        lastDoneKm: (data['lastDoneKm'] as num?)?.toInt() ?? 0,
      );
}

class Vehicle {
  Vehicle({
    required this.id,
    required this.kind,
    required this.name,
    this.model = '',
    required this.consumption,
    this.fuelType = FuelType.superFuel,
    this.plate = '',
    this.odometer = 0,
    this.fixedMonthly = 0,
    List<MaintenanceItem>? maintenance,
  }) : maintenance = maintenance ?? defaultMaintenance(kind, odometer);

  final String id;
  final VehicleKind kind;
  final String name;
  final String model;

  /// Consumo promedio en litros cada 100 km.
  final double consumption;
  final FuelType fuelType;
  final String plate;

  /// Kilometraje actual.
  final int odometer;

  /// Costos fijos mensuales (seguro, patente, cochera). No se imputan a
  /// los viajes porque se pagan igual aunque el vehículo no se use.
  final double fixedMonthly;
  final List<MaintenanceItem> maintenance;

  bool get isCar => kind == VehicleKind.car;
  String get kindLabel => isCar ? 'Auto' : 'Moto';
  IconData get icon =>
      isCar ? Icons.directions_car_filled_rounded : Icons.two_wheeler_rounded;

  /// Costo de combustible por km, para un precio por litro dado.
  double fuelPerKm(double pricePerLiter) => consumption / 100 * pricePerLiter;

  /// Desgaste mecánico por km: Σ costo / vida útil.
  double get wearPerKm =>
      maintenance.fold(0.0, (sum, item) => sum + item.costPerKm);

  /// Costo real por km: combustible + desgaste.
  double realCostPerKm(double pricePerLiter) =>
      fuelPerKm(pricePerLiter) + wearPerKm;

  /// Ítems a los que les quedan menos de 1.000 km (o ya vencidos).
  List<MaintenanceItem> get dueSoon => maintenance
      .where((item) => item.remainingKm(odometer) < 1000)
      .toList();

  Vehicle copyWith({
    String? id,
    VehicleKind? kind,
    String? name,
    String? model,
    double? consumption,
    FuelType? fuelType,
    String? plate,
    int? odometer,
    double? fixedMonthly,
    List<MaintenanceItem>? maintenance,
  }) =>
      Vehicle(
        id: id ?? this.id,
        kind: kind ?? this.kind,
        name: name ?? this.name,
        model: model ?? this.model,
        consumption: consumption ?? this.consumption,
        fuelType: fuelType ?? this.fuelType,
        plate: plate ?? this.plate,
        odometer: odometer ?? this.odometer,
        fixedMonthly: fixedMonthly ?? this.fixedMonthly,
        maintenance: maintenance ?? this.maintenance,
      );

  Map<String, dynamic> toMap({bool isNew = false}) => {
        'kind': kind.name,
        'name': name,
        'model': model,
        'consumption': consumption,
        'fuelType': fuelType.name,
        'plate': plate,
        'odometer': odometer,
        'fixedMonthly': fixedMonthly,
        'maintenance': maintenance.map((m) => m.toMap()).toList(),
        if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      };

  factory Vehicle.fromMap(String id, Map<String, dynamic> data) {
    final kind = data['kind'] == 'moto' ? VehicleKind.moto : VehicleKind.car;
    final odometer = (data['odometer'] as num?)?.toInt() ??
        (data['kilometers'] as num?)?.toInt() ??
        0;
    final raw = data['maintenance'] as List? ?? const [];
    // Versiones anteriores guardaban el mantenimiento como texto: en ese
    // caso se usa la plantilla de referencia.
    final hasItems = raw.isNotEmpty && raw.first is Map;
    return Vehicle(
      id: id,
      kind: kind,
      name: data['name'] as String? ?? '',
      model: data['model'] as String? ?? '',
      consumption: (data['consumption'] as num?)?.toDouble() ?? 0,
      fuelType: FuelType.fromName(data['fuelType'] as String?),
      plate: data['plate'] as String? ?? '',
      odometer: odometer,
      fixedMonthly: (data['fixedMonthly'] as num?)?.toDouble() ?? 0,
      maintenance: hasItems
          ? raw
              .map((e) => MaintenanceItem.fromMap(Map<String, dynamic>.from(e as Map)))
              .toList()
          : defaultMaintenance(kind, odometer),
    );
  }
}

/// Plantillas de mantenimiento con valores de referencia (Mendoza, 2026).
/// Con estos valores el desgaste da ≈ $73/km en auto y ≈ $55/km en moto,
/// los mismos del documento del proyecto. El usuario puede editarlos.
List<MaintenanceItem> defaultMaintenance(VehicleKind kind, [int odometer = 0]) {
  final rows = kind == VehicleKind.car
      ? const [
          ('Aceite y filtro', 85000.0, 10000),
          ('Cubiertas (x4)', 1200000.0, 50000),
          ('Pastillas de freno', 120000.0, 30000),
          ('Filtros de aire y habitáculo', 60000.0, 15000),
          ('Service general', 200000.0, 20000),
          ('Batería', 180000.0, 60000),
          ('Amortiguadores', 600000.0, 80000),
          ('Kit de distribución', 350000.0, 60000),
          ('Embrague', 700000.0, 100000),
        ]
      : const [
          ('Aceite y filtro', 35000.0, 3000),
          ('Cubiertas (x2)', 280000.0, 15000),
          ('Kit de transmisión', 150000.0, 15000),
          ('Pastillas de freno', 40000.0, 10000),
          ('Service general', 60000.0, 6000),
          ('Bujía y filtro de aire', 12000.0, 12000),
        ];
  var i = 0;
  return rows
      .map((r) => MaintenanceItem(
            id: '${kind.name}-${i++}',
            name: r.$1,
            cost: r.$2,
            lifeKm: r.$3,
            // Se asume que el último cambio fue a mitad de su vida útil.
            lastDoneKm: (odometer - (r.$3 ~/ 2)).clamp(0, odometer < 0 ? 0 : odometer),
          ))
      .toList();
}
