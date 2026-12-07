import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/usuario.dart';

/// Lectura y escritura de perfiles en /usuarios/{uid}.
class UsuarioService {
  UsuarioService(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _documento(String uid) =>
      _firestore.collection('usuarios').doc(uid);

  Future<Usuario?> obtener(String uid) async {
    final snapshot = await _documento(uid)
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 12));
    final datos = snapshot.data();
    if (!snapshot.exists || datos == null) return null;
    return Usuario.fromJson(snapshot.id, datos);
  }

  Future<Usuario> actualizar(String uid, Map<String, dynamic> cambios) async {
    final documento = _documento(uid);
    await documento.update({
      ...cambios,
      'fechaActualizacion': FieldValue.serverTimestamp(),
    });
    final snapshot = await documento.get();
    final datos = snapshot.data();
    if (datos == null) {
      throw StateError('No se encontró el perfil del usuario.');
    }
    return Usuario.fromJson(snapshot.id, datos);
  }
}
