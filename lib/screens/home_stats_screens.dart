// Inicio (09) y Estadísticas (15 / 17 / 36).

import 'package:flutter/material.dart';

import '../models/trip.dart';
import '../services/weather_service.dart';
import '../state/app_store.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'trip_screens.dart';
import 'vehicle_screens.dart';

/// 09 · Inicio.
class HomeTab extends StatefulWidget {
  const HomeTab({super.key, required this.store, required this.onPlan, required this.onGoTo});
  final AppStore store;
  final VoidCallback onPlan;

  /// Cambia de pestaña (1 = vehículos, 3 = estadísticas, 4 = perfil).
  final ValueChanged<int> onGoTo;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  late final Future<WeatherSnapshot?> weather = WeatherService.current(mendoza);

  AppStore get store => widget.store;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final monthTrips = store.tripsSince(DateTime(now.year, now.month, 1));
    final monthSpent = monthTrips.fold(0.0, (s, t) => s + t.chosenCost);
    final monthSavings = monthTrips.fold(0.0, (s, t) => s + t.savings);
    final alerts = [
      for (final v in store.vehicles)
        for (final m in v.dueSoon) (v, m),
    ];
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('¡Hola, ${store.userName}!',
                        style: const TextStyle(color: AppColors.navy, fontSize: 23, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    FutureBuilder<WeatherSnapshot?>(
                      future: weather,
                      builder: (context, snap) {
                        final w = snap.data;
                        if (w == null) {
                          return const Text('¿Qué viaje hacemos hoy?', style: TextStyle(color: AppColors.muted));
                        }
                        return Text(
                          'Mendoza: ${w.description.toLowerCase()}, ${w.temperature.round()} °C'
                          '${w.badForMoto ? ' · ojo con la moto' : ''}',
                          style: TextStyle(color: w.badForMoto ? AppColors.red : AppColors.muted),
                        );
                      },
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => widget.onGoTo(4),
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.blueSoft,
                  child: Text(store.userName.isEmpty ? '?' : store.userName[0].toUpperCase(),
                      style: const TextStyle(color: AppColors.blue, fontWeight: FontWeight.w800, fontSize: 18)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // Tarjeta principal: planificar.
          InkWell(
            onTap: widget.onPlan,
            borderRadius: BorderRadius.circular(24),
            child: Ink(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.blue, AppColors.blueDark]),
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [BoxShadow(color: Color(0x33087CF5), blurRadius: 20, offset: Offset(0, 10))],
              ),
              child: const Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('¿Auto o moto?', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800)),
                        SizedBox(height: 6),
                        Text('Calculá el costo real de tu próximo viaje',
                            style: TextStyle(color: Colors.white, height: 1.35)),
                        SizedBox(height: 14),
                        DecoratedBox(
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.all(Radius.circular(20))),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            child: Text('Planificar viaje', style: TextStyle(color: AppColors.blue, fontWeight: FontWeight.w800)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Icon(Icons.directions_car_filled_rounded, color: Colors.white, size: 44),
                      Icon(Icons.two_wheeler_rounded, color: Color(0xFFFFD08A), size: 44),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: MetricCard(
                  label: 'Gastado este mes',
                  value: money(monthSpent),
                  foot: '${monthTrips.length} viajes',
                  icon: Icons.account_balance_wallet_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricCard(
                  label: 'Ahorro este mes',
                  value: money(monthSavings),
                  foot: 'eligiendo con datos',
                  icon: Icons.savings_outlined,
                  color: AppColors.green,
                ),
              ),
            ],
          ),
          if (alerts.isNotEmpty) ...[
            const SizedBox(height: 14),
            InfoBanner(
              icon: Icons.build_circle_outlined,
              color: AppColors.orange,
              title: 'Mantenimiento próximo',
              text: alerts.take(3).map((a) => '${a.$2.name} (${a.$1.name})').join(' · '),
            ),
          ],
          SectionTitle(title: 'Tus vehículos', action: 'Ver todos', onAction: () => widget.onGoTo(1)),
          if (store.vehicles.isEmpty)
            AppCard(
              onTap: () => openVehicleForm(context, store),
              child: const Row(
                children: [
                  Icon(Icons.add_circle_outline_rounded, color: AppColors.blue),
                  SizedBox(width: 10),
                  Expanded(child: Text('Agregá tu auto y tu moto para calcular con tus datos reales.')),
                ],
              ),
            )
          else
            for (final v in store.vehicles.take(3))
              VehicleTile(
                vehicle: v,
                costPerKm: v.realCostPerKm(store.priceForVehicle(v)),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => VehicleDetailScreen(store: store, vehicleId: v.id)),
                ),
              ),
          SectionTitle(
            title: 'Últimos viajes',
            action: 'Ver historial',
            onAction: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => HistoryScreen(store: store))),
          ),
          if (store.trips.isEmpty)
            const AppCard(child: Text('Todavía no guardaste viajes.', style: TextStyle(color: AppColors.muted)))
          else
            for (final t in store.trips.take(3))
              TripTile(
                trip: t,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => TripDetailScreen(store: store, trip: t)),
                ),
              ),
        ],
      ),
    );
  }
}

/// 15 / 17 / 36 · Estadísticas.
class StatsTab extends StatefulWidget {
  const StatsTab({super.key, required this.store});
  final AppStore store;

  @override
  State<StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends State<StatsTab> {
  String period = 'Mes';

  DateTime get cutoff {
    final now = DateTime.now();
    switch (period) {
      case 'Mes':
        return DateTime(now.year, now.month, 1);
      case '3 meses':
        return DateTime(now.year, now.month - 2, 1);
      default:
        return DateTime(now.year, 1, 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final trips = widget.store.tripsSince(cutoff);
    double sum(Iterable<TripRecord> list, double Function(TripRecord) f) => list.fold(0.0, (s, t) => s + f(t));
    final total = sum(trips, (t) => t.chosenCost);
    final km = sum(trips, (t) => t.kilometers);
    final carTrips = trips.where((t) => !t.usedMoto);
    final motoTrips = trips.where((t) => t.usedMoto);
    final carTotal = sum(carTrips, (t) => t.chosenCost);
    final motoTotal = sum(motoTrips, (t) => t.chosenCost);
    final fuel = sum(trips, (t) => t.chosen.fuel);
    final wear = sum(trips, (t) => t.chosen.wear);
    final extras = sum(trips, (t) => t.chosen.tolls + t.chosen.parking);
    final savings = sum(trips, (t) => t.savings);
    final allCar = sum(trips, (t) => t.car.total);

    // Últimos 6 meses para el gráfico de barras.
    final now = DateTime.now();
    final months = [for (var i = 5; i >= 0; i--) DateTime(now.year, now.month - i, 1)];
    double monthTotal(DateTime m, bool moto) => widget.store.trips
        .where((t) => t.date.year == m.year && t.date.month == m.month && t.usedMoto == moto)
        .fold(0.0, (s, t) => s + t.chosenCost);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          const PageHeading(title: 'Estadísticas', subtitle: 'Tus gastos reales, con datos claros'),
          const SizedBox(height: 16),
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 'Mes', label: Text('Este mes')),
              ButtonSegment(value: '3 meses', label: Text('3 meses')),
              ButtonSegment(value: 'Año', label: Text('Este año')),
            ],
            selected: {period},
            onSelectionChanged: (s) => setState(() => period = s.first),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: MetricCard(label: 'Gasto total', value: money(total), foot: '${trips.length} viajes', icon: Icons.account_balance_wallet_outlined)),
              const SizedBox(width: 12),
              Expanded(child: MetricCard(label: 'Distancia', value: '${decimal(km, 0)} km', foot: km > 0 ? '${money(total / km)} por km' : 'sin viajes', icon: Icons.route_rounded, color: AppColors.purple)),
            ],
          ),
          const SizedBox(height: 12),
          AppCard(
            color: AppColors.greenSoft,
            child: Row(
              children: [
                const Icon(Icons.savings_rounded, color: AppColors.green, size: 34),
                const SizedBox(width: 12),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(text: 'Ahorraste '),
                        TextSpan(text: money(savings), style: const TextStyle(fontWeight: FontWeight.w800)),
                        TextSpan(
                          text: allCar > 0
                              ? ' eligiendo bien. Si hubieras ido siempre en auto habrías gastado ${money(allCar)}.'
                              : ' en este período.',
                        ),
                      ],
                    ),
                    style: const TextStyle(color: AppColors.ink, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Gasto por vehículo', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    DonutChart(
                      size: 130,
                      values: [(carTotal, AppColors.blue), (motoTotal, AppColors.orange)],
                      center: money(total),
                      caption: 'total',
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LegendDot(color: AppColors.blue, label: 'Auto', value: money(carTotal)),
                          Text('${carTrips.length} viajes', style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                          const SizedBox(height: 12),
                          LegendDot(color: AppColors.orange, label: 'Moto', value: money(motoTotal)),
                          Text('${motoTrips.length} viajes', style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('¿En qué se fue la plata?', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy)),
                const SizedBox(height: 12),
                SplitBar(parts: [(fuel, AppColors.blue), (wear, AppColors.purple), (extras, AppColors.muted)]),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 14,
                  runSpacing: 6,
                  children: [
                    LegendDot(color: AppColors.blue, label: 'Nafta', value: money(fuel)),
                    LegendDot(color: AppColors.purple, label: 'Desgaste', value: money(wear)),
                    LegendDot(color: AppColors.muted, label: 'Peajes y estac.', value: money(extras)),
                  ],
                ),
                if (total > 0) ...[
                  const SizedBox(height: 10),
                  Text(
                    'El desgaste es el ${(wear / total * 100).round()} % de tu gasto: la parte que no ves cuando cargás nafta.',
                    style: const TextStyle(color: AppColors.muted, fontSize: 12.5, height: 1.4),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Últimos 6 meses', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy)),
                const SizedBox(height: 6),
                const Row(
                  children: [
                    LegendDot(color: AppColors.blue, label: 'Auto'),
                    SizedBox(width: 14),
                    LegendDot(color: AppColors.orange, label: 'Moto'),
                  ],
                ),
                const SizedBox(height: 14),
                MonthlyBars(
                  labels: [for (final m in months) monthName(m.month)],
                  car: [for (final m in months) monthTotal(m, false)],
                  moto: [for (final m in months) monthTotal(m, true)],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
