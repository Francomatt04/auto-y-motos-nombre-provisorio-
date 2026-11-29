// Pantallas de viajes: nuevo viaje (11 / 19), resultado con alerta de clima
// (12 / 13), detalle del viaje (22) e historial (16).

import 'package:flutter/material.dart';

import '../models/trip.dart';
import '../models/vehicle.dart';
import '../services/cost_calculator.dart';
import '../services/weather_service.dart';
import '../state/app_store.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

/// 11 / 19 · Planificar un viaje.
class TripFormScreen extends StatefulWidget {
  const TripFormScreen({super.key, required this.store});
  final AppStore store;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final formKey = GlobalKey<FormState>();
  final origin = TextEditingController(text: 'Casa');
  final destination = TextEditingController();
  final distance = TextEditingController();
  final tolls = TextEditingController();
  final parkingCar = TextEditingController();
  final parkingMoto = TextEditingController();

  Place? originPlace;
  Place? destinationPlace;
  String? carId;
  String? motoId;
  bool locating = false;
  bool estimating = false;
  bool calculating = false;
  String? distanceNote;

  AppStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    if (store.cars.isNotEmpty) carId = store.cars.first.id;
    if (store.motos.isNotEmpty) motoId = store.motos.first.id;
  }

  @override
  void dispose() {
    for (final c in [origin, destination, distance, tolls, parkingCar, parkingMoto]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> useMyLocation() async {
    setState(() => locating = true);
    final place = await WeatherService.currentLocation();
    if (!mounted) return;
    setState(() {
      locating = false;
      if (place != null) {
        originPlace = place;
        origin.text = 'Mi ubicación';
      }
    });
    if (place == null) showMessage(context, 'No se pudo obtener tu ubicación. Revisá los permisos.');
  }

  Future<void> estimateDistance() async {
    if (destination.text.trim().isEmpty) {
      showMessage(context, 'Escribí el destino primero.');
      return;
    }
    setState(() => estimating = true);
    final from = (origin.text == 'Mi ubicación' && originPlace != null)
        ? originPlace
        : await WeatherService.search(origin.text);
    final to = await WeatherService.search(destination.text);
    if (!mounted) return;
    setState(() => estimating = false);
    if (from == null || to == null) {
      showMessage(context, 'No encontramos ${from == null ? 'el origen' : 'el destino'}. Probá con el nombre de la localidad o cargá los km a mano.');
      return;
    }
    final km = WeatherService.roadDistanceKm(from, to);
    setState(() {
      originPlace = from;
      destinationPlace = to;
      distance.text = decimal(km < 1 ? 1 : km);
      distanceNote = 'Estimado entre ${from.name} y ${to.name}. Podés corregirlo.';
    });
  }

  Future<void> calculate() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    setState(() => calculating = true);
    final km = parseNumber(distance.text);
    final car = carId == null ? null : store.vehicleById(carId!);
    final moto = motoId == null ? null : store.vehicleById(motoId!);
    final carCost = tripCost(
      vehicle: car,
      kind: VehicleKind.car,
      km: km,
      fuelPrice: car == null ? store.priceFor(FuelType.superFuel) : store.priceForVehicle(car),
      tolls: parseNumber(tolls.text),
      parking: parseNumber(parkingCar.text),
    );
    final motoCost = tripCost(
      vehicle: moto,
      kind: VehicleKind.moto,
      km: km,
      fuelPrice: moto == null ? store.priceFor(FuelType.superFuel) : store.priceForVehicle(moto),
      tolls: parseNumber(tolls.text) / 2, // las motos suelen pagar la mitad del peaje
      parking: parseNumber(parkingMoto.text),
    );
    // Clima en el destino (o en el origen, o en Mendoza si no hay datos).
    final weather = await WeatherService.current(destinationPlace ?? originPlace ?? mendoza);
    if (!mounted) return;
    setState(() => calculating = false);
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => TripResultScreen(
          store: store,
          origin: origin.text.trim().isEmpty ? 'Origen' : origin.text.trim(),
          destination: destination.text.trim().isEmpty ? 'Destino' : destination.text.trim(),
          kilometers: km,
          car: carCost,
          moto: motoCost,
          weather: weather,
          usedReferenceCar: car == null,
          usedReferenceMoto: moto == null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo viaje')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
          children: [
            const Text('¿A dónde vas?', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.navy)),
            const SizedBox(height: 4),
            const Text('Completá el trayecto y comparamos el costo real.', style: TextStyle(color: AppColors.muted)),
            const SizedBox(height: 18),
            AppCard(
              child: Column(
                children: [
                  AppTextField(
                    controller: origin,
                    label: 'Origen',
                    icon: Icons.trip_origin_rounded,
                    onChanged: (_) => originPlace = null,
                    suffix: locating
                        ? const Padding(padding: EdgeInsets.all(12), child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)))
                        : IconButton(
                            tooltip: 'Usar mi ubicación',
                            icon: const Icon(Icons.my_location_rounded, color: AppColors.blue),
                            onPressed: useMyLocation,
                          ),
                  ),
                  const SizedBox(height: 10),
                  AppTextField(
                    controller: destination,
                    label: 'Destino (ej.: Godoy Cruz)',
                    icon: Icons.location_on_outlined,
                    onChanged: (_) => destinationPlace = null,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: distance,
                          label: 'Distancia (km)',
                          icon: Icons.route_rounded,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: positiveValidator('Ingresá los km'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 52,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
                          onPressed: estimating ? null : estimateDistance,
                          icon: estimating
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.auto_fix_high_rounded, size: 18),
                          label: const Text('Estimar'),
                        ),
                      ),
                    ],
                  ),
                  if (distanceNote != null) ...[
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(distanceNote!, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                    ),
                  ],
                ],
              ),
            ),
            const SectionTitle(title: 'Vehículos a comparar'),
            _VehiclePicker(
              label: 'Auto',
              vehicles: store.cars,
              value: carId,
              onChanged: (id) => setState(() => carId = id),
            ),
            const SizedBox(height: 10),
            _VehiclePicker(
              label: 'Moto',
              vehicles: store.motos,
              value: motoId,
              onChanged: (id) => setState(() => motoId = id),
            ),
            const SectionTitle(title: 'Gastos del viaje (opcional)'),
            AppTextField(controller: tolls, label: 'Peaje del auto', icon: Icons.toll_outlined, keyboardType: TextInputType.number),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: AppTextField(controller: parkingCar, label: 'Estac. auto', icon: Icons.local_parking_rounded, keyboardType: TextInputType.number)),
                const SizedBox(width: 10),
                Expanded(child: AppTextField(controller: parkingMoto, label: 'Estac. moto', icon: Icons.local_parking_rounded, keyboardType: TextInputType.number)),
              ],
            ),
            const SizedBox(height: 8),
            const Text('La moto paga la mitad del peaje del auto.', style: TextStyle(color: AppColors.muted, fontSize: 12)),
            const SizedBox(height: 20),
            calculating
                ? const Center(
                    child: Column(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 8),
                        Text('Calculando y consultando el clima…', style: TextStyle(color: AppColors.muted)),
                      ],
                    ),
                  )
                : FilledButton.icon(onPressed: calculate, icon: const Icon(Icons.calculate_rounded), label: const Text('Calcular costo real')),
          ],
        ),
      ),
    );
  }
}

class _VehiclePicker extends StatelessWidget {
  const _VehiclePicker({required this.label, required this.vehicles, required this.value, required this.onChanged});
  final String label;
  final List<Vehicle> vehicles;
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final isCar = label == 'Auto';
    if (vehicles.isEmpty) {
      return InfoBanner(
        icon: isCar ? Icons.directions_car_outlined : Icons.two_wheeler_outlined,
        color: AppColors.muted,
        text: 'No cargaste ningún ${label.toLowerCase()}: usamos uno de referencia (${isCar ? '7' : '2,2'} L/100 km).',
      );
    }
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(isCar ? Icons.directions_car_rounded : Icons.two_wheeler_rounded, color: AppColors.forCar(isCar)),
      ),
      items: [for (final v in vehicles) DropdownMenuItem(value: v.id, child: Text(v.name))],
      onChanged: onChanged,
    );
  }
}

/// 12 · Resultado del viaje (incluye la alerta de clima, 13).
class TripResultScreen extends StatefulWidget {
  const TripResultScreen({
    super.key,
    required this.store,
    required this.origin,
    required this.destination,
    required this.kilometers,
    required this.car,
    required this.moto,
    required this.weather,
    this.usedReferenceCar = false,
    this.usedReferenceMoto = false,
  });
  final AppStore store;
  final String origin;
  final String destination;
  final double kilometers;
  final CostBreakdown car;
  final CostBreakdown moto;
  final WeatherSnapshot? weather;
  final bool usedReferenceCar;
  final bool usedReferenceMoto;

  @override
  State<TripResultScreen> createState() => _TripResultScreenState();
}

class _TripResultScreenState extends State<TripResultScreen> {
  bool saving = false;

  Future<void> save(String mode) async {
    setState(() => saving = true);
    try {
      await widget.store.addTrip(TripRecord(
        origin: widget.origin,
        destination: widget.destination,
        kilometers: widget.kilometers,
        car: widget.car,
        moto: widget.moto,
        mode: mode,
        weather: widget.weather,
      ));
      if (!mounted) return;
      Navigator.of(context).popUntil((r) => r.isFirst);
      showMessage(context, 'Viaje guardado en tu historial.');
    } catch (_) {
      if (mounted) {
        setState(() => saving = false);
        showMessage(context, 'No se pudo guardar. Revisá tu conexión.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final rec = recommend(car: widget.car, moto: widget.moto, weather: widget.weather);
    final weather = widget.weather;
    final recColor = rec.mode == 'Moto' ? AppColors.orange : AppColors.blue;
    return Scaffold(
      appBar: AppBar(title: const Text('Resultado')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
        children: [
          Text('${widget.origin} › ${widget.destination}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.navy)),
          const SizedBox(height: 4),
          Text('${decimal(widget.kilometers)} km · auto ${duration(widget.car.hours)} · moto ${duration(widget.moto.hours)}',
              style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 16),
          if (weather != null && weather.badForMoto) ...[
            // 13 · Alerta de clima
            InfoBanner(
              icon: Icons.thunderstorm_rounded,
              color: AppColors.red,
              title: 'Alerta de clima',
              text: '${weather.reason}. ${weather.description}, ${weather.temperature.round()} °C. No se recomienda viajar en moto.',
            ),
            const SizedBox(height: 12),
          ] else if (weather != null) ...[
            InfoBanner(
              icon: Icons.wb_sunny_rounded,
              color: AppColors.green,
              text: '${weather.description}, ${weather.temperature.round()} °C. El clima acompaña para ir en moto.',
            ),
            const SizedBox(height: 12),
          ] else ...[
            const InfoBanner(
              icon: Icons.cloud_off_rounded,
              color: AppColors.muted,
              text: 'No pudimos consultar el clima (sin conexión). La recomendación usa solo los costos.',
            ),
            const SizedBox(height: 12),
          ],
          // Recomendación
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: recColor,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Icon(rec.mode == 'Moto' ? Icons.two_wheeler_rounded : Icons.directions_car_filled_rounded, color: Colors.white, size: 40),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(rec.title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(rec.explanation, style: const TextStyle(color: Colors.white, height: 1.35)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _CostColumn(title: 'AUTO', cost: widget.car, color: AppColors.blue, reference: widget.usedReferenceCar, best: rec.mode == 'Auto')),
              const SizedBox(width: 10),
              Expanded(child: _CostColumn(title: 'MOTO', cost: widget.moto, color: AppColors.orange, reference: widget.usedReferenceMoto, best: rec.mode == 'Moto')),
            ],
          ),
          const SizedBox(height: 14),
          if (rec.fuelOnlyRatio > 0)
            InfoBanner(
              icon: Icons.lightbulb_outline_rounded,
              color: AppColors.purple,
              title: 'El dato que la nafta esconde',
              text: 'Contando solo nafta, el auto parece ${decimal(rec.fuelOnlyRatio)} veces más caro que la moto. '
                  'Con el desgaste incluido, la diferencia real es de ${decimal(rec.realRatio)} veces.',
            ),
          const SizedBox(height: 20),
          const Text('¿Con cuál vas a viajar?', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy, fontSize: 16)),
          const SizedBox(height: 10),
          if (saving)
            const Center(child: CircularProgressIndicator())
          else ...[
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: recColor),
              onPressed: () => save(rec.mode),
              icon: Icon(rec.mode == 'Moto' ? Icons.two_wheeler_rounded : Icons.directions_car_rounded),
              label: Text('Guardar: voy en ${rec.mode.toLowerCase()}'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => save(rec.mode == 'Moto' ? 'Auto' : 'Moto'),
              child: Text('Guardar: voy en ${rec.mode == 'Moto' ? 'auto' : 'moto'}'),
            ),
          ],
        ],
      ),
    );
  }
}

class _CostColumn extends StatelessWidget {
  const _CostColumn({required this.title, required this.cost, required this.color, required this.reference, required this.best});
  final String title;
  final CostBreakdown cost;
  final Color color;
  final bool reference;
  final bool best;

  @override
  Widget build(BuildContext context) {
    TextStyle small(Color c) => TextStyle(color: c, fontSize: 12);
    Widget row(String label, double value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(children: [Expanded(child: Text(label, style: small(AppColors.muted))), Text(money(value), style: small(AppColors.ink))]),
        );
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: best ? color : AppColors.line, width: best ? 2 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w800, letterSpacing: .8)),
              const Spacer(),
              if (best) Icon(Icons.verified_rounded, color: color, size: 18),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(money(cost.total), style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w800, fontSize: 24)),
          ),
          Text(cost.vehicleName, maxLines: 1, overflow: TextOverflow.ellipsis, style: small(AppColors.muted)),
          const SizedBox(height: 8),
          SplitBar(height: 8, parts: [(cost.fuel, color), (cost.wear, AppColors.purple), (cost.tolls + cost.parking, AppColors.muted)]),
          const SizedBox(height: 8),
          row('Nafta', cost.fuel),
          row('Desgaste', cost.wear),
          if (cost.tolls > 0) row('Peaje', cost.tolls),
          if (cost.parking > 0) row('Estacionam.', cost.parking),
          if (reference) ...[
            const SizedBox(height: 6),
            Text('Vehículo de referencia', style: small(AppColors.orange)),
          ],
        ],
      ),
    );
  }
}

/// 16 · Historial de viajes.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.store});
  final AppStore store;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String filter = 'Todos';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final trips = widget.store.trips
            .where((t) => filter == 'Todos' || t.mode == filter)
            .toList();
        return Scaffold(
          appBar: AppBar(title: const Text('Historial de viajes')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 'Todos', label: Text('Todos')),
                  ButtonSegment(value: 'Auto', label: Text('Auto')),
                  ButtonSegment(value: 'Moto', label: Text('Moto')),
                ],
                selected: {filter},
                onSelectionChanged: (s) => setState(() => filter = s.first),
              ),
              const SizedBox(height: 14),
              if (trips.isEmpty)
                const EmptyState(
                  icon: Icons.route_outlined,
                  title: 'No hay viajes',
                  message: 'Cuando calcules y guardes un viaje, va a aparecer acá.',
                ),
              for (final t in trips)
                TripTile(
                  trip: t,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(builder: (_) => TripDetailScreen(store: widget.store, trip: t)),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// 22 · Detalle del viaje.
class TripDetailScreen extends StatelessWidget {
  const TripDetailScreen({super.key, required this.store, required this.trip});
  final AppStore store;
  final TripRecord trip;

  @override
  Widget build(BuildContext context) {
    final chosen = trip.chosen;
    final color = trip.usedMoto ? AppColors.orange : AppColors.blue;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del viaje'),
        actions: [
          IconButton(
            tooltip: 'Eliminar',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () async {
              final ok = await confirmAction(context, title: 'Eliminar viaje', message: 'Se borra del historial y de las estadísticas.');
              if (!ok || !context.mounted) return;
              await store.deleteTrip(trip);
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    VehicleAvatar(isCar: !trip.usedMoto),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${trip.origin} › ${trip.destination}',
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: AppColors.navy)),
                          Text('${shortDate(trip.date)} · ${decimal(trip.kilometers)} km',
                              style: const TextStyle(color: AppColors.muted)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Fuiste en ${trip.mode.toLowerCase()}${chosen.vehicleName.isEmpty ? '' : ' (${chosen.vehicleName})'}',
                    style: TextStyle(color: color, fontWeight: FontWeight.w700)),
                Text(money(chosen.total), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: AppColors.navy)),
                if (trip.savings > 0)
                  StatusChip(text: 'Ahorraste ${money(trip.savings)} frente al ${trip.usedMoto ? 'auto' : 'moto'}', color: AppColors.green, icon: Icons.savings_outlined)
                else if (trip.savings < 0)
                  StatusChip(text: 'Gastaste ${money(-trip.savings)} más que en ${trip.usedMoto ? 'auto' : 'moto'}', color: AppColors.orange),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Desglose', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy)),
                const SizedBox(height: 10),
                SplitBar(parts: [(chosen.fuel, color), (chosen.wear, AppColors.purple), (chosen.tolls + chosen.parking, AppColors.muted)]),
                const SizedBox(height: 10),
                DetailRow(label: 'Combustible', value: money(chosen.fuel)),
                DetailRow(label: 'Desgaste mecánico', value: money(chosen.wear)),
                DetailRow(label: 'Peaje', value: money(chosen.tolls)),
                DetailRow(label: 'Estacionamiento', value: money(chosen.parking)),
                if (chosen.hours > 0) DetailRow(label: 'Tiempo estimado', value: duration(chosen.hours)),
                const Divider(height: 20),
                DetailRow(label: 'Total', value: money(chosen.total), bold: true),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Comparación', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy)),
                const SizedBox(height: 8),
                DetailRow(label: 'En auto', value: money(trip.car.total), color: AppColors.blue),
                DetailRow(label: 'En moto', value: money(trip.moto.total), color: AppColors.orange),
              ],
            ),
          ),
          if (trip.weather != null) ...[
            const SizedBox(height: 12),
            InfoBanner(
              icon: trip.weather!.badForMoto ? Icons.thunderstorm_rounded : Icons.wb_sunny_rounded,
              color: trip.weather!.badForMoto ? AppColors.red : AppColors.green,
              title: 'Clima al planificar',
              text: '${trip.weather!.description}, ${trip.weather!.temperature.round()} °C'
                  '${trip.weather!.badForMoto ? '. ${trip.weather!.reason}.' : ''}',
            ),
          ],
        ],
      ),
    );
  }
}
