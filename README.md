# ¿Auto o moto?

App móvil que calcula el **costo real por kilómetro** de tus vehículos —combustible **más desgaste mecánico**— y compara antes de cada viaje si conviene ir en auto o en moto, teniendo en cuenta el clima.

Trabajo Final 2026 · Licenciatura en Comunicación Digital e Interactiva · UCA Mendoza
**Franco Sampirisi · Maximiliano Leyes**

## Probar la app

- **Versión web (iPhone, Android y computadora):** https://francomatt04.github.io/auto-y-motos-nombre-provisorio-/
- **QR:** [`docs/qr/qr.svg`](docs/qr/qr.svg) — abre la versión web con la cámara del celular.
- **APK para Android:** se publica en la sección *Releases* del repositorio.

## Qué hace

- Registro e inicio de sesión con correo (Firebase Authentication).
- Vehículos con consumo, combustible y mantenimiento (costo y vida útil de cada pieza).
- Costo real por km = `consumo ÷ 100 × precio del litro + Σ (costo de la pieza ÷ vida útil en km)`.
- Planificador de viajes: distancia estimada, ubicación actual, peajes, estacionamiento y tiempo.
- Clima en tiempo real (Open-Meteo) con alerta si no conviene ir en moto.
- Historial, estadísticas con gráficos y ahorro acumulado.
- Datos guardados en la nube (Cloud Firestore), cada usuario solo ve los suyos.
- Modo demostración sin cuenta.

## Documentación

| Documento | Archivo |
|---|---|
| Documento del proyecto | [`¿Auto o Moto_ — Documento del Proyecto.pdf`](%C2%BFAuto%20o%20Moto_%20%E2%80%94%20Documento%20del%20Proyecto.pdf) |
| Manual de herramientas para crear una App | [`docs/manual/manual.html`](docs/manual/manual.html) (versión PDF en la entrega) |
| Código fuente explicado | [`docs/codigo/codigo.html`](docs/codigo/codigo.html) (versión PDF en la entrega) |
| Conectar Firebase paso a paso | [`FIREBASE.md`](FIREBASE.md) |
| Reglas de seguridad de la base de datos | [`firestore.rules`](firestore.rules) |

## Estructura del código

```
lib/
├── main.dart            arranca Firebase y la app
├── app.dart             flujo: portada → presentación → cuenta → app
├── theme.dart           colores y estilos
├── firebase_options.dart
├── models/              vehículos, mantenimiento y viajes
├── services/            Firebase, cálculo de costos, clima y ubicación
├── state/               estado central sincronizado con Firestore
├── screens/             todas las pantallas
├── widgets/             componentes visuales reutilizables
└── utils/               formato de dinero, fechas y números
```

## Ejecutar en una computadora

Se necesita Flutter instalado.

```bash
flutter pub get
flutter run -d chrome           # versión web
flutter build apk --release     # APK para Android
flutter analyze                 # revisión del código
flutter test                    # genera las capturas del manual
```

## Publicación web

El flujo `.github/workflows/pages.yml` compila la app y la publica en GitHub Pages cada vez que se suben cambios a `main` (Settings → Pages → origen: *GitHub Actions*).

Para que el inicio de sesión funcione en la web, el dominio `francomatt04.github.io` tiene que estar en Firebase → Authentication → Configuración → Dominios autorizados.
