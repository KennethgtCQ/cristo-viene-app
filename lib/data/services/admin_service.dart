import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminService {
  AdminService(this.db, this.auth);
  final FirebaseFirestore db;
  final FirebaseAuth auth;

  String get uid => auth.currentUser?.uid ??
      (throw StateError('La sesión administrativa expiró.'));
}
