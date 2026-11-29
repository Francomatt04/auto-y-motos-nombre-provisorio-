// Estado central de la app: vehículos, viajes, perfil y precios.
//
// Funciona en dos modos:
// - Modo demostración: datos de ejemplo en memoria (se pierden al cerrar).
// - Con cuenta: todo se lee y guarda en Cloud Firestore en tiempo real.
//
// Las pantallas escuchan este objeto (ChangeNotifier) y se redibujan solas
// cuando algo cambia.

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart'
    show DocumentSnapshot, FieldValue, QuerySnapshot, SetOptions;
import 'package:flutter/foundation.dart';

import '../models/trip.dart';
import '../models/vehicle.dart';
import '../services/cloud_service.dart';

/// Precios de referencia por litro (Mendoza, septiembre 2026).
const defaultFuelPrices = {
  FuelType.superFuel: 2100.0,
  FuelType.premium: 2550.0,
  FuelType.diesel: 2250.0,
};

class AppStore extends ChangeNotifier {
  AppStore() {
    _loadDemoData();
  }

  final List<Vehicle> vehicles = [];
  final List<TripRecord> trips = [];
  final Map<FuelType, double> fuelPrices = Map.of(defaultFuelPrices);

  String userName = 'Invitado';

  /// Usuario conectado a Firebase (null = modo demostración).
  String? uid;
  String? email;
  bool get isCloud => uid != null;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _vehiclesSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _tripsSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userSub;

  // ---------------- Consultas útiles ----------------

  List<Vehicle> get cars => vehicles.where((v) => v.isCar).toList();
  List<Vehicle> get motos => vehicles.where((v) => !v.isCar).toList();

  Vehicle? vehicleById(String id) {
    for (final v in vehicles) {
      if (v.id == id) return v;
    }
    return null;
  }

  double priceFor(FuelType type) => fuelPrices[type] ?? 2100;
  double priceForVehicle(Vehicle v) => priceFor(v.fuelType);

  double get totalKilometers => trips.fold(0.0, (s, t) => s + t.kilometers);
  double get totalSpent => trips.fold(0.0, (s, t) => s + t.chosenCost);

  /// Ahorro acumulado frente a haber elegido siempre la otra opción.
  double get totalSavings => trips.fold(0.0, (s, t) => s + t.savings);

  List<TripRecord> tripsSince(DateTime from) =>
      trips.where((t) => !t.date.isBefore(from)).toList();

  // ---------------- Conexión con Firebase ----------------

  /// Empieza a escuchar los datos del usuario en Firestore.
  void connect(String userId, String? userEmail) {
    disconnect(reloadDemo: false);
    uid = userId;
    email = userEmail;
    userName = (userEmail ?? 'Usuario').split('@').first;
    vehicles.clear();
    trips.clear();
    fuelPrices
      ..clear()
      ..addAll(defaultFuelPrices);
    notifyListeners();

    _userSub = CloudService.userDoc(userId).snapshots().listen((doc) {
      final data = doc.data();
      if (data == null) return;
      final name = (data['name'] as String?)?.trim();
      if (name != null && name.isNotEmpty) userName = name;
      final prices = data['fuelPrices'];
      if (prices is Map) {
        for (final type in FuelType.values) {
          final value = prices[type.name];
          if (value is num) fuelPrices[type] = value.toDouble();
        }
      }
      notifyListeners();
    });
    _vehiclesSub = CloudService.vehicles(userId)
        .orderBy('createdAt')
        .snapshots()
        .listen((snap) {
      vehicles
        ..clear()
        ..addAll(snap.docs.map((d) => Vehicle.fromMap(d.id, d.data())));
      notifyListeners();
    });
    _tripsSub = CloudService.trips(userId)
        .orderBy('date', descending: true)
        .snapshots()
        .listen((snap) {
      trips
        ..clear()
        ..addAll(snap.docs.map((d) => TripRecord.fromMap(d.id, d.data())));
      notifyListeners();
    });
  }

  /// Deja de escuchar Firestore y vuelve al modo demostración.
  void disconnect({bool reloadDemo = true}) {
    _vehiclesSub?.cancel();
    _tripsSub?.cancel();
    _userSub?.cancel();
    _vehiclesSub = null;
    _tripsSub = null;
    _userSub = null;
    uid = null;
    email = null;
    if (reloadDemo) _loadDemoData();
  }

  /// Entra en modo demostración con un nombre.
  void startDemo(String name) {
    disconnect();
    userName = name;
    notifyListeners();
  }

  // ---------------- Vehículos ----------------

  Future<void> saveVehicle(Vehicle vehicle) async {
    final isNew = vehicleById(vehicle.id) == null;
    if (isCloud) {
      // Firestore avisa el cambio y el listener actualiza la lista.
      if (isNew) {
        await CloudService.vehicles(uid!).add(vehicle.toMap(isNew: true));
      } else {
        await CloudService.vehicles(uid!).doc(vehicle.id).set(vehicle.toMap(), SetOptions(merge: true));
      }
      return;
    }
    final index = vehicles.indexWhere((v) => v.id == vehicle.id);
    if (index >= 0) {
      vehicles[index] = vehicle;
    } else {
      vehicles.add(vehicle);
    }
    notifyListeners();
  }

  Future<void> deleteVehicle(Vehicle vehicle) async {
    if (isCloud) {
      await CloudService.vehicles(uid!).doc(vehicle.id).delete();
      return;
    }
    vehicles.removeWhere((v) => v.id == vehicle.id);
    notifyListeners();
  }

  /// Registra que se hizo un mantenimiento al kilometraje actual.
  Future<void> registerService(Vehicle vehicle, MaintenanceItem item, int odometer) {
    final updated = vehicle.copyWith(
      odometer: odometer > vehicle.odometer ? odometer : vehicle.odometer,
      maintenance: vehicle.maintenance
          .map((m) => m.id == item.id ? m.copyWith(lastDoneKm: odometer) : m)
          .toList(),
    );
    return saveVehicle(updated);
  }

  // ---------------- Viajes ----------------

  Future<void> addTrip(TripRecord trip) async {
    if (isCloud) {
      await CloudService.trips(uid!).add(trip.toMap());
      return;
    }
    trips.insert(0, trip);
    notifyListeners();
  }

  Future<void> deleteTrip(TripRecord trip) async {
    if (isCloud && trip.id.isNotEmpty) {
      await CloudService.trips(uid!).doc(trip.id).delete();
      return;
    }
    trips.remove(trip);
    notifyListeners();
  }

  // ---------------- Perfil y configuración ----------------

  Future<void> updateName(String name) async {
    userName = name;
    notifyListeners();
    if (isCloud) {
      await CloudService.userDoc(uid!).set({'name': name}, SetOptions(merge: true));
    }
  }

  Future<void> updateFuelPrices(Map<FuelType, double> prices) async {
    fuelPrices.addAll(prices);
    notifyListeners();
    if (isCloud) {
      await CloudService.userDoc(uid!).set({
        'fuelPrices': {for (final e in fuelPrices.entries) e.key.name: e.value},
      }, SetOptions(merge: true));
    }
  }

  Future<void> sendFeedback(int stars, String comment) async {
    if (!isCloud) return;
    await CloudService.feedback(uid!).add({
      'stars': stars,
      'comment': comment,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  void dispose() {
    _vehiclesSub?.cancel();
    _tripsSub?.cancel();
    _userSub?.cancel();
    super.dispose();
  }

  // ---------------- Datos de ejemplo ----------------

  void _loadDemoData() {
    userName = 'Invitado';
    fuelPrices
      ..clear()
      ..addAll(defaultFuelPrices);
    vehicles
      ..clear()
      ..addAll([
        Vehicle(
          id: 'corolla',
          kind: VehicleKind.car,
          name: 'Toyota Corolla',
          model: 'XEi · 2018',
          consumption: 7.0,
          plate: 'AB 123 CD',
          odometer: 84200,
          fixedMonthly: 95000,
        ),
        Vehicle(
          id: 'twister',
          kind: VehicleKind.moto,
          name: 'Honda Twister',
          model: 'CB 250 · 2022',
          consumption: 2.2,
          plate: 'A 456 XYZ',
          odometer: 28100,
          fixedMonthly: 28000,
        ),
      ]);
    final car = vehicles[0];
    final moto = vehicles[1];
    TripRecord demoTrip(String from, String to, double km, String mode, int daysAgo) {
      CostBreakdown cost(Vehicle v) => CostBreakdown(
            vehicleName: v.name,
            fuel: km * v.fuelPerKm(2100),
            wear: km * v.wearPerKm,
            tolls: 0,
            parking: v.isCar && to == 'Centro' ? 2500 : 0,
            hours: km / (v.isCar ? 30 : 34),
          );
      return TripRecord(
        origin: from,
        destination: to,
        kilometers: km,
        car: cost(car),
        moto: cost(moto),
        mode: mode,
        date: DateTime.now().subtract(Duration(days: daysAgo)),
      );
    }

    trips
      ..clear()
      ..addAll([
        demoTrip('Casa', 'UCA', 12, 'Moto', 1),
        demoTrip('Casa', 'Centro', 8, 'Moto', 4),
        demoTrip('Casa', 'Chacras de Coria', 18, 'Auto', 9),
        demoTrip('UCA', 'Casa', 12, 'Moto', 20),
        demoTrip('Casa', 'Maipú', 26, 'Auto', 45),
        demoTrip('Casa', 'Luján de Cuyo', 22, 'Moto', 80),
        demoTrip('Casa', 'Potrerillos', 64, 'Auto', 130),
      ]);
    notifyListeners();
  }
}
