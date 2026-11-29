// Configuración del proyecto de Firebase "auto-o-moto".
//
// Estos valores identifican el proyecto (no son contraseñas): la seguridad
// de los datos la dan las reglas de Firestore (ver firestore.rules).
// Se obtienen en Firebase console › Configuración del proyecto › Tus apps.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    if (defaultTargetPlatform == TargetPlatform.android) return android;
    throw UnsupportedError(
      'Firebase solo está configurado para Android y Web.',
    );
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBm1eX3BuvgjE1huBQLsSLcB9kIZgZ1gEU',
    appId: '1:93272532216:web:ea6cf043a09aeec5fc470d',
    messagingSenderId: '93272532216',
    projectId: 'auto-o-moto',
    authDomain: 'auto-o-moto.firebaseapp.com',
    storageBucket: 'auto-o-moto.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBm1eX3BuvgjE1huBQLsSLcB9kIZgZ1gEU',
    appId: '1:93272532216:android:739da81dd1a11e35fc470d',
    messagingSenderId: '93272532216',
    projectId: 'auto-o-moto',
    storageBucket: 'auto-o-moto.firebasestorage.app',
  );
}
