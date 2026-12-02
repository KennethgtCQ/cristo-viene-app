import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EditorService {
  EditorService(this._db, this._auth);
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  String get uid =>
      _auth.currentUser?.uid ??
      (throw StateError('Inicia sesión para gestionar publicaciones.'));

  CollectionReference<Map<String, dynamic>> get publicaciones =>
      _db.collection('boletin');
}
