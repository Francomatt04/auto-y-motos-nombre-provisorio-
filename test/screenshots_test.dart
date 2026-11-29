// Genera capturas reales de las pantallas para el manual.
//
// Ejecutar:  flutter test test/screenshots_test.dart
// Las imágenes quedan en docs/manual/img/.
//
// Usa el modo demostración (sin Firebase) y las fuentes Roboto que trae
// el SDK de Flutter, para que las capturas se vean igual que en el celular.

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show FontLoader;

import 'package:auto_o_moto/models/trip.dart';
import 'package:auto_o_moto/models/vehicle.dart';
import 'package:auto_o_moto/screens/auth_screens.dart';
import 'package:auto_o_moto/screens/profile_screens.dart';
import 'package:auto_o_moto/screens/shell.dart';
import 'package:auto_o_moto/screens/trip_screens.dart';
import 'package:auto_o_moto/screens/vehicle_screens.dart';
import 'package:auto_o_moto/screens/welcome_screens.dart';
import 'package:auto_o_moto/services/cloud_service.dart';
import 'package:auto_o_moto/services/cost_calculator.dart';
import 'package:auto_o_moto/state/app_store.dart';
import 'package:auto_o_moto/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

final rootKey = GlobalKey();
const outDir = 'docs/manual/img';

Future<void> loadFonts() async {
  final sdk = Platform.environment['FLUTTER_ROOT'] ?? 'C:/Users/maxil/Downloads/flutter';
  final dir = '$sdk/bin/cache/artifacts/material_fonts';
  Future<ByteData> font(String name) async =>
      ByteData.sublistView(File('$dir/$name').readAsBytesSync());
  final roboto = FontLoader('Roboto');
  for (final f in ['roboto-regular.ttf', 'roboto-medium.ttf', 'roboto-bold.ttf', 'roboto-black.ttf']) {
    roboto.addFont(font(f));
  }
  await roboto.load();
  await (FontLoader('MaterialIcons')..addFont(font('materialicons-regular.otf'))).load();
}

Future<void> show(WidgetTester tester, Widget screen) async {
  await tester.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    builder: (context, child) => RepaintBoundary(key: rootKey, child: child),
    home: screen,
  ));
  await settle(tester);
}

Future<void> settle(WidgetTester tester) async {
  // Deja que terminen las consultas de red (fallan rápido en pruebas) y animaciones.
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}

Future<void> shot(WidgetTester tester, String name) async {
  await settle(tester);
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(rootKey));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$outDir/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(loadFonts);

  testWidgets('capturas para el manual', (tester) async {
    tester.view.physicalSize = const Size(390, 844) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final store = AppStore()..startDemo('Maxi');
    final car = store.cars.first;
    final moto = store.motos.first;

    // 01 · Portada (con la foto)
    await show(tester, WelcomeScreen(onStart: () {}, onLogin: () {}));
    await tester.runAsync(() => precacheImage(const AssetImage(splashImage), tester.element(find.byType(WelcomeScreen))));
    await shot(tester, '01_portada');

    // 18 · Presentación
    await show(tester, OnboardingScreen(onDone: () {}));
    await shot(tester, '02_presentacion');

    // 02 / 03 · Login y registro (simulando Firebase activo)
    CloudService.enabled = true;
    await show(tester, AuthScreen(onAuthenticated: (_) {}, onDemo: () {}));
    await shot(tester, '03_login');
    await tester.tap(find.text('¿No tenés cuenta? Registrate'));
    await shot(tester, '04_registro');
    CloudService.enabled = false;

    await show(tester, AccountCreatedScreen(name: 'Maxi', onContinue: () {}));
    await shot(tester, '05_cuenta_creada');

    // App principal: inicio, vehículos, estadísticas, perfil
    await show(tester, AppShell(store: store, onLogout: () {}));
    await shot(tester, '06_inicio');
    await tester.tap(find.text('Vehículos').last);
    await shot(tester, '07_vehiculos');
    await tester.tap(find.text('Estadísticas').last);
    await settle(tester);
    await tester.tap(find.text('3 meses'));
    await shot(tester, '08_estadisticas');
    await tester.tap(find.text('Perfil').last);
    await shot(tester, '09_perfil');

    await show(tester, VehicleDetailScreen(store: store, vehicleId: car.id));
    await shot(tester, '10_mi_auto');
    await show(tester, VehicleDetailScreen(store: store, vehicleId: moto.id));
    await shot(tester, '11_mi_moto');
    await show(tester, VehicleFormScreen(store: store, initialKind: VehicleKind.moto));
    await shot(tester, '12_agregar_vehiculo');

    // Nuevo viaje con datos cargados
    await show(tester, TripFormScreen(store: store));
    await tester.enterText(find.widgetWithText(TextFormField, 'Destino (ej.: Godoy Cruz)'), 'UCA');
    await tester.enterText(find.widgetWithText(TextFormField, 'Distancia (km)'), '12');
    await shot(tester, '13_nuevo_viaje');

    CostBreakdown cost(dynamic v, VehicleKind k) => tripCost(
          vehicle: v, kind: k, km: 12, fuelPrice: 2100, tolls: 0, parking: k == VehicleKind.car ? 2500 : 0);
    final carCost = cost(car, VehicleKind.car);
    final motoCost = cost(moto, VehicleKind.moto);
    await show(
      tester,
      TripResultScreen(
        store: store, origin: 'Casa', destination: 'UCA', kilometers: 12,
        car: carCost, moto: motoCost,
        weather: const WeatherSnapshot(temperature: 24, description: 'Despejado', badForMoto: false),
      ),
    );
    await shot(tester, '14_resultado');
    await show(
      tester,
      TripResultScreen(
        store: store, origin: 'Casa', destination: 'UCA', kilometers: 12,
        car: carCost, moto: motoCost,
        weather: const WeatherSnapshot(temperature: 11, description: 'Lluvia', badForMoto: true, reason: 'Está lloviendo'),
      ),
    );
    await shot(tester, '15_alerta_clima');

    await show(tester, HistoryScreen(store: store));
    await shot(tester, '16_historial');
    await show(tester, TripDetailScreen(store: store, trip: store.trips.first));
    await shot(tester, '17_detalle_viaje');
    await show(tester, SettingsScreen(store: store));
    await shot(tester, '18_configuracion');
    await show(tester, const HelpScreen());
    await shot(tester, '19_ayuda');
    await show(tester, RateScreen(store: store));
    await shot(tester, '20_calificar');
    await show(tester, EditProfileScreen(store: store));
    await shot(tester, '21_editar_perfil');
  });
}
