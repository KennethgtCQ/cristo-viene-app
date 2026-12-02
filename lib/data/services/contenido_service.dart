import 'package:cloud_firestore/cloud_firestore.dart';

/// Consultas de contenido público y peticiones del usuario autenticado.
class ContenidoService {
  ContenidoService(this._firestore);

  final FirebaseFirestore _firestore;

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> eventos() async =>
      (await _firestore
              .collection('eventos')
              .where('activo', isEqualTo: true)
              .get())
          .docs;

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> predicas() async =>
      (await _firestore.collection('predicas').get()).docs;

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> capitulos(
    String idPlaylist,
  ) async =>
      (await _firestore
              .collection('predicas')
              .doc(idPlaylist)
              .collection('capitulos')
              .orderBy('orden')
              .get())
          .docs;

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
  ministerios() async =>
      (await _firestore
              .collection('ministerios')
              .where('activo', isEqualTo: true)
              .where('publico', isEqualTo: true)
              .get())
          .docs;

  Future<DocumentSnapshot<Map<String, dynamic>>> ministerio(String id) =>
      _firestore.collection('ministerios').doc(id).get();

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
  publicaciones() async =>
      (await _firestore
              .collection('boletin')
              .where('estado', isEqualTo: 'publicada')
              .orderBy('fechaPublicacion', descending: true)
              .limit(50)
              .get())
          .docs;

  Future<DocumentSnapshot<Map<String, dynamic>>> publicacion(String id) =>
      _firestore.collection('boletin').doc(id).get();

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
  peticiones() async =>
      (await _firestore
              .collection('peticionesOracion')
              .where('visibilidad', isEqualTo: 'publica')
              .orderBy('fechaActualizacion', descending: true)
              .limit(50)
              .get())
          .docs;

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> misPeticiones(
    String uid,
  ) async =>
      (await _firestore
              .collection('peticionesOracion')
              .where('idAutor', isEqualTo: uid)
              .orderBy('fechaCreacion', descending: true)
              .get())
          .docs;

  Future<void> crearPeticion(Map<String, dynamic> datos) async {
    await _firestore.collection('peticionesOracion').add(datos);
  }

  Future<Map<String, dynamic>?> obtenerPerfil(String uid) async =>
      (await _firestore.collection('usuarios').doc(uid).get()).data();

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> notificaciones(
    String uid,
  ) async =>
      (await _firestore
              .collection('usuarios')
              .doc(uid)
              .collection('notificaciones')
              .orderBy('fechaActualizacion', descending: true)
              .limit(50)
              .get())
          .docs;
}
