# Conectar ¿Auto o Moto? con Firebase

La app usa **Firebase Authentication** (registro e inicio de sesión con correo) y **Cloud Firestore** (base de datos de vehículos y viajes). Mientras Firebase no esté configurado, la app funciona igual en **modo demostración**.

## Estructura de la base de datos

```
users/{uid}                  nombre, email, createdAt
users/{uid}/vehicles/{id}    kind, name, model, consumption, plate, kilometers, maintenance, createdAt
users/{uid}/trips/{id}       origin, destination, kilometers, costCar, costMoto, mode, date
```

Cada usuario ve solo sus propios datos (reglas en `firestore.rules`).

## Paso 1 — Crear el proyecto en Firebase

1. Entrá a <https://console.firebase.google.com> con tu cuenta de Google.
2. **Agregar proyecto** → nombre: `auto-o-moto` → podés desactivar Google Analytics → **Crear**.

## Paso 2 — Activar el inicio de sesión con correo

1. Menú **Compilación → Authentication → Comenzar**.
2. Pestaña **Método de acceso** → **Correo electrónico/contraseña** → activar → **Guardar**.

## Paso 3 — Crear la base de datos

1. Menú **Compilación → Firestore Database → Crear base de datos**.
2. Ubicación: `southamerica-east1 (São Paulo)`.
3. Elegí **Iniciar en modo de producción**.
4. Pestaña **Reglas**: borrá lo que hay, pegá el contenido de `firestore.rules` y tocá **Publicar**.

## Paso 4 — Registrar las apps y copiar la configuración

### Android
1. En **Configuración del proyecto** (ícono de engranaje) → **Tus apps** → ícono de **Android**.
2. Nombre del paquete: `com.example.auto_o_moto` → **Registrar app**.
3. No hace falta descargar `google-services.json` ni tocar Gradle: seguí hasta terminar.

### Web (para la demo en GitHub Pages)
1. **Agregar app** → ícono **</>** (Web) → apodo `auto-o-moto-web` → **Registrar app**.
2. Firebase muestra un bloque `const firebaseConfig = { ... }`. Esos valores son los que se usan abajo.

### Completar `lib/firebase_options.dart`

Reemplazá el contenido del archivo por esto, con los valores de tu proyecto. Los de Android están en **Configuración del proyecto → Tus apps → app Android**:

```dart
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    if (defaultTargetPlatform == TargetPlatform.android) return android;
    throw UnsupportedError('Plataforma sin configurar');
  }

  static const web = FirebaseOptions(
    apiKey: 'COPIAR',
    appId: 'COPIAR',
    messagingSenderId: 'COPIAR',
    projectId: 'COPIAR',
    authDomain: 'COPIAR',
    storageBucket: 'COPIAR',
  );

  static const android = FirebaseOptions(
    apiKey: 'COPIAR',
    appId: 'COPIAR',            // empieza con 1:...:android:...
    messagingSenderId: 'COPIAR',
    projectId: 'COPIAR',
    storageBucket: 'COPIAR',
  );
}
```

> Alternativa automática: con la [Firebase CLI](https://firebase.google.com/docs/cli) instalada, `dart pub global activate flutterfire_cli` y luego `flutterfire configure` genera este archivo solo.

Estos valores no son contraseñas: identifican el proyecto y la seguridad la dan las reglas de Firestore.

## Paso 5 — Probar

1. En Windows, activá el **Modo de desarrollador** (Configuración → Sistema → Para programadores). Flutter lo necesita para compilar con plugins.
2. Abrí el emulador de Android y ejecutá:

   ```
   flutter run
   ```

3. Tocá **Comenzar → ¿No tenés cuenta? Registrate**, creá un usuario y agregá un vehículo y un viaje.
4. En la consola de Firebase vas a ver el usuario en **Authentication** y los datos en **Firestore Database → users**.

## Generar el APK

```
flutter build apk --release
```

El archivo queda en `build/app/outputs/flutter-apk/app-release.apk`.
