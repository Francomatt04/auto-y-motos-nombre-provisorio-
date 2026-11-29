// Estructura principal con la barra de navegación inferior:
// Inicio · Vehículos · Planificar · Estadísticas · Perfil.

import 'package:flutter/material.dart';

import '../state/app_store.dart';
import 'home_stats_screens.dart';
import 'profile_screens.dart';
import 'trip_screens.dart';
import 'vehicle_screens.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.store, required this.onLogout});
  final AppStore store;
  final VoidCallback onLogout;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;

  void openPlanner() => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => TripFormScreen(store: widget.store)),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final pages = [
          HomeTab(store: widget.store, onPlan: openPlanner, onGoTo: (i) => setState(() => index = i)),
          VehiclesTab(store: widget.store),
          const SizedBox.shrink(), // "Planificar" abre una pantalla aparte
          StatsTab(store: widget.store),
          ProfileTab(
            store: widget.store,
            onVehicles: () => setState(() => index = 1),
            onLogout: widget.onLogout,
          ),
        ];
        return Scaffold(
          body: IndexedStack(index: index, children: pages),
          bottomNavigationBar: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (i) => i == 2 ? openPlanner() : setState(() => index = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Inicio'),
              NavigationDestination(
                  icon: Icon(Icons.directions_car_outlined), selectedIcon: Icon(Icons.directions_car_filled_rounded), label: 'Vehículos'),
              NavigationDestination(icon: Icon(Icons.add_circle_rounded, size: 34), label: 'Planificar'),
              NavigationDestination(icon: Icon(Icons.bar_chart_rounded), label: 'Estadísticas'),
              NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Perfil'),
            ],
          ),
        );
      },
    );
  }
}
