import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// Inicio de sesión y registro con Firebase Authentication.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get cambiosDeSesion => _auth.authStateChanges();

  Future<void> entrar(String correo, String contrasena) async {
    await _auth.signInWithEmailAndPassword(
      email: correo.trim(),
      password: contrasena,
    );
  }

  /// Crea la cuenta y su documento en "usuarios" con rol de participante.
  /// El rol de facilitador solo se asigna desde la consola de Firebase.
  Future<void> registrar(String nombre, String correo, String contrasena) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: correo.trim(),
      password: contrasena,
    );
    final usuario = cred.user;
    if (usuario == null) return;
    await usuario.updateDisplayName(nombre.trim());
    await FirebaseFirestore.instance.collection('usuarios').doc(usuario.uid).set({
      'nombre': nombre.trim(),
      'rol': 'participante',
      'creado': FieldValue.serverTimestamp(),
    });
  }

  Future<void> salir() => _auth.signOut();

  /// Traduce los códigos de error de Firebase a mensajes claros.
  static String mensajeDeError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
        case 'invalid-email':
          return 'Correo o contraseña incorrectos.';
        case 'email-already-in-use':
          return 'Ya existe una cuenta con ese correo.';
        case 'weak-password':
          return 'La contraseña es demasiado débil.';
        case 'too-many-requests':
          return 'Demasiados intentos. Espera unos minutos.';
        case 'network-request-failed':
          return 'Sin conexión a internet.';
      }
    }
    if (error is FirebaseException && error.code == 'permission-denied') {
      return 'No tienes permiso para hacer esta acción.';
    }
    return 'No se pudo completar la acción. Intenta de nuevo.';
  }
}
