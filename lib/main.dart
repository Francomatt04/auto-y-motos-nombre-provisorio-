// Punto de entrada de ¿Auto o Moto?
//
// Estructura del código:
//   main.dart              › arranca Firebase y la app
//   app.dart               › flujo de pantallas (bienvenida, cuenta, app)
//   theme.dart             › colores y estilos
//   models/                › datos: vehículos, mantenimiento y viajes
//   services/              › Firebase, cálculo de costos, clima y ubicación
//   state/app_store.dart   › estado central (sincronizado con Firestore)
//   screens/               › todas las pantallas
//   widgets/common.dart    › componentes visuales reutilizables
//   utils/format.dart      › formato de dinero, fechas y números

import 'package:flutter/material.dart';

import 'app.dart';
import 'services/cloud_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CloudService.init();
  runApp(const AutoOMotoApp());
}
