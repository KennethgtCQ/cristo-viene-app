import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MinisterioGestionService {
  MinisterioGestionService(this._db, this._auth);

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  String get uid =>
      _auth.currentUser?.uid ??
      (throw StateError('Inicia sesión para gestionar el ministerio.'));

  CollectionReference<Map<String, dynamic>> miembros(String idMinisterio) =>
      _db.collection('ministerios').doc(idMinisterio).collection('miembros');

  CollectionReference<Map<String, dynamic>> asistencia(String idMinisterio) =>
      _db.collection('ministerios').doc(idMinisterio).collection('asistencia');

  Query<Map<String, dynamic>> eventos(String idMinisterio) => _db
      .collection('eventos')
      .where('idMinisterio', isEqualTo: idMinisterio)
      .orderBy('fecha', descending: true)
      .limit(50);
}
