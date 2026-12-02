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
              .where(
                Filter.or(
                  Filter('esAnonima', isEqualTo: false),
                  Filter('idAutor', isNull: true),
                ),
              )
              .orderBy('fechaActualizacion', descending: true)
              .limit(50)
              .get())
          .docs;

  Future<List<DocumentSnapshot<Map<String, dynamic>>>> misPeticiones(
    String uid,
  ) async {
    final peticiones = _firestore.collection('peticionesOracion');
    final propias = await peticiones.where('idAutor', isEqualTo: uid).get();
    final autorias = await _firestore
        .collection('autoriasPeticiones')
        .where('uid', isEqualTo: uid)
        .get();
    final anonimas = await Future.wait(
      autorias.docs.map((a) => peticiones.doc(a.id).get()),
    );
    final todas = [
      ...propias.docs.cast<DocumentSnapshot<Map<String, dynamic>>>(),
      ...anonimas.where((doc) => doc.exists),
    ];
    return todas..sort(
      (a, b) => (b.get('fechaCreacion') as Timestamp).compareTo(
        a.get('fechaCreacion') as Timestamp,
      ),
    );
  }

  Future<void> crearPeticion(Map<String, dynamic> datos) async {
    final peticion = _firestore.collection('peticionesOracion').doc();
    final lote = _firestore.batch();
    if (datos['esAnonima'] == true) {
      lote.set(_firestore.collection('autoriasPeticiones').doc(peticion.id), {
        'uid': datos['idAutor'],
      });
      datos = {...datos, 'idAutor': null};
    }
    lote.set(peticion, datos);
    await lote.commit();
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
