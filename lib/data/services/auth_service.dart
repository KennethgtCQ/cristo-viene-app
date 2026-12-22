import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'push_service.dart';

/// Puerta de acceso a Firebase Authentication.
class AuthService {
  AuthService(this._auth);

  final FirebaseAuth _auth;

  Stream<User?> get estadoAuth => _auth.authStateChanges();
  String? get uidActual => _auth.currentUser?.uid;

  Future<UserCredential> ingresar(String correo, String contrasena) =>
      _auth.signInWithEmailAndPassword(email: correo, password: contrasena);

  Future<UserCredential> ingresarConProveedor(AuthProvider proveedor) => kIsWeb
      ? _auth.signInWithPopup(proveedor)
      : _auth.signInWithProvider(proveedor);

  Future<void> cerrarSesion() async {
    await PushService.salir();
    await _auth.signOut();
  }
}
