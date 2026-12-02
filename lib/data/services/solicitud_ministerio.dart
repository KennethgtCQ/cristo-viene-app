import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SolicitudMinisterio {
  static Stream<String?> estado(String id) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return Stream.error(StateError('Inicia sesión.'));
    return FirebaseFirestore.instance
        .collection('ministerios')
        .doc(id)
        .collection('miembros')
        .doc(uid)
        .snapshots()
        .map((s) => s.data()?['estado'] as String?);
  }

  static Future<void> enviar(String id) async {
    await FirebaseFunctions.instance
        .httpsCallable('solicitarUnionMinisterio')
        .call({'idMinisterio': id});
  }
}
