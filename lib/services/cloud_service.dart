// Acceso a Firebase: autenticación (Firebase Auth) y base de datos (Cloud Firestore).
//
// Estructura de datos en Firestore:
//
//   users/{uid}                 › nombre, email, fecha de alta
//   users/{uid}/vehicles/{id}   › vehículos del usuario
//   users/{uid}/trips/{id}      › historial de viajes del usuario
//
// Cada usuario solo puede leer y escribir sus propios documentos
// (ver firestore.rules).

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';

class CloudService {
  CloudService._();

  /// true si Firebase se inicializó bien; false = la app corre en modo demo.
  static bool enabled = false;

  /// Intenta conectar con Firebase. Si el proyecto no está configurado,
  /// no rompe la app: queda en modo demostración.
  static Future<void> init() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      enabled = true;
    } catch (_) {
      enabled = false;
    }
  }

  static FirebaseAuth get _auth => FirebaseAuth.instance;
  static FirebaseFirestore get _db => FirebaseFirestore.instance;

  static User? get currentUser => enabled ? _auth.currentUser : null;

  // ---------- Autenticación ----------

  static Future<User> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return cred.user!;
  }

  static Future<User> register(String email, String password, {String? name}) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = cred.user!;
    await _db.collection('users').doc(user.uid).set({
      'email': email,
      'name': (name == null || name.isEmpty) ? email.split('@').first : name,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return user;
  }

  static Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  /// Envía el correo para verificar la cuenta.
  static Future<void> sendVerification() async {
    await _auth.setLanguageCode('es');
    await _auth.currentUser?.sendEmailVerification();
  }

  /// Vuelve a consultar a Firebase si el correo ya fue verificado.
  static Future<bool> refreshVerified() async {
    await _auth.currentUser?.reload();
    return _auth.currentUser?.emailVerified ?? false;
  }

  static Future<void> signOut() => _auth.signOut();

  /// Traduce los códigos de error de Firebase Auth a mensajes en castellano.
  static String friendlyError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'El correo no es válido.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Correo o contraseña incorrectos.';
        case 'email-already-in-use':
          return 'Ya existe una cuenta con ese correo.';
        case 'weak-password':
          return 'La contraseña debe tener al menos 6 caracteres.';
        case 'too-many-requests':
          return 'Demasiados intentos. Probá de nuevo en unos minutos.';
        case 'network-request-failed':
          return 'Sin conexión a internet.';
      }
      return error.message ?? 'No se pudo completar la operación.';
    }
    return 'No se pudo completar la operación.';
  }

  // ---------- Base de datos ----------

  /// Documento del usuario: nombre, email y precios de combustible.
  static DocumentReference<Map<String, dynamic>> userDoc(String uid) =>
      _db.collection('users').doc(uid);

  /// Calificaciones y comentarios que el usuario envía desde la app.
  static CollectionReference<Map<String, dynamic>> feedback(String uid) =>
      _db.collection('users').doc(uid).collection('feedback');

  static CollectionReference<Map<String, dynamic>> vehicles(String uid) =>
      _db.collection('users').doc(uid).collection('vehicles');

  static CollectionReference<Map<String, dynamic>> trips(String uid) =>
      _db.collection('users').doc(uid).collection('trips');
}
